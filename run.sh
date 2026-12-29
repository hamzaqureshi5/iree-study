#!/bin/bash
# Compile a model, save all its IR and logs in one place, and run it.
#
#   ./run.sh small cpu        models: small, parallel, branch, mnist
#   ./run.sh small cuda       targets: cpu, cuda
#
# Everything goes to out/<model>/<target>/ and is replaced on every run.
set -e
cd "$(dirname "$0")"        # the folder of this script
TOOLS=~/iree-build/tools
MODEL=$1
TARGET=$2

case $MODEL in
  small)    FILE=models/small.mlir;                RUN="--function=main --input=1x4xf32=1,2,3,4" ;;
  parallel) FILE=models/parallel.mlir;             RUN="--function=main --input=512x512xf32=1 --input=512x512xf32=2" ;;
  branch)   FILE=models/branch.mlir;               RUN="--function=main --input=64x64xf32=1 --input=64x64xf32=2 --input=128x64xf32=3" ;;
  mnist)    FILE=~/iree/samples/models/mnist.mlir; RUN="--function=predict --input=1x28x28x1xf32=0.5" ;;
  *) echo "usage: ./run.sh small|parallel|branch|mnist cpu|cuda"; exit 1 ;;
esac

case $TARGET in
  cpu)  DEVICE=local-task
        FLAGS="--iree-hal-target-device=local --iree-hal-local-target-device-backends=llvm-cpu --iree-llvmcpu-target-cpu=host" ;;
  cuda) DEVICE=cuda
        FLAGS="--iree-hal-target-device=cuda --iree-cuda-target=sm_120"
        # use the GPU with the most free memory
        export CUDA_VISIBLE_DEVICES=$(nvidia-smi --query-gpu=index,memory.free --format=csv,noheader,nounits | sort -t, -k2 -nr | head -1 | cut -d, -f1) ;;
  *) echo "usage: ./run.sh small|parallel|branch|mnist cpu|cuda"; exit 1 ;;
esac

OUT=out/$MODEL/$TARGET
rm -rf $OUT
mkdir -p $OUT/passes/5-dispatch-creation $OUT/passes/6-flow $OUT/passes/7-stream $OUT/passes/8-executable-sources
SHORT="--mlir-elide-elementsattrs-if-larger=16"    # print big weights as "..."

# 1. Compile, saving the IR after every phase
$TOOLS/iree-compile $FILE $FLAGS $SHORT -o $OUT/model.vmfb --dump-compilation-phases-to=$OUT/phases

# 2. Save the IR after every pass that changes it, for phases 5, 6, 7 and 8
PRINT="$SHORT --mlir-disable-threading --mlir-print-ir-module-scope --mlir-print-ir-after-all --mlir-print-ir-after-change"
$TOOLS/iree-compile $FILE $FLAGS --compile-to=global-optimization -o $OUT/tmp4.mlir
$TOOLS/iree-compile $FILE $FLAGS --compile-to=dispatch-creation   -o $OUT/tmp5.mlir
$TOOLS/iree-compile $FILE $FLAGS --compile-to=flow                -o $OUT/tmp6.mlir
$TOOLS/iree-compile $FILE $FLAGS --compile-to=stream              -o $OUT/tmp7.mlir
$TOOLS/iree-compile $OUT/tmp4.mlir $PRINT --compile-from=global-optimization --compile-to=dispatch-creation -o /dev/null 2> $OUT/tmp5.log
$TOOLS/iree-compile $OUT/tmp5.mlir $PRINT --compile-from=dispatch-creation --compile-to=flow -o /dev/null 2> $OUT/tmp6.log
$TOOLS/iree-compile $OUT/tmp6.mlir $PRINT --compile-from=flow --compile-to=stream -o /dev/null 2> $OUT/tmp7.log
$TOOLS/iree-compile $OUT/tmp7.mlir $PRINT --compile-from=stream --compile-to=executable-sources -o /dev/null 2> $OUT/tmp8.log

# split each log into one file per pass: 01-PassName.mlir, 02-PassName.mlir ...
split_log() {
  awk -v dir=$2 -v digits=${3:-2} '/IR Dump After/ { file = ""; if ($0 !~ /OpPipelineAdaptor/) {
                     n++; name = $6; sub(":", "", name); file = sprintf("%s/%0" digits "d-%s.mlir", dir, n, name) } }
                 file { print > file }' $1
}
split_log $OUT/tmp5.log $OUT/passes/5-dispatch-creation
split_log $OUT/tmp6.log $OUT/passes/6-flow
split_log $OUT/tmp7.log $OUT/passes/7-stream
split_log $OUT/tmp8.log $OUT/passes/8-executable-sources

# phases 11 (HAL) and 12 (VM), only for small and mnist for now
if [ $MODEL = small ] || [ $MODEL = mnist ]; then
  mkdir -p $OUT/passes/11-hal $OUT/passes/12-vm
  $TOOLS/iree-compile $FILE $FLAGS --compile-to=executable-targets -o $OUT/$MODEL.mlir
  $TOOLS/iree-compile $OUT/$MODEL.mlir $PRINT --compile-from=executable-targets --compile-to=hal -o /dev/null 2> $OUT/tmp11.log
  split_log $OUT/tmp11.log $OUT/passes/11-hal 3        # 3 digits in the file number
  $TOOLS/iree-compile $FILE $FLAGS --compile-to=hal -o $OUT/$MODEL.mlir
  $TOOLS/iree-compile $OUT/$MODEL.mlir $PRINT --compile-from=hal --compile-to=vm -o /dev/null 2> $OUT/tmp12.log
  split_log $OUT/tmp12.log $OUT/passes/12-vm
fi

# write what the pass does, and why, at the top of each file (text is in docs/pass-comments.txt)
for DIR in $OUT/passes/*; do
  BEFORE=
  for F in $DIR/*.mlir; do
    NAME=$(basename $F .mlir); NAME=${NAME#*-}; NAME=${NAME%Pass}
    LINE=$(grep "^$NAME |" docs/pass-comments.txt || echo "$NAME | (no comment written yet) | -")
    { echo "// PASS: $NAME"
      echo "// WHAT: $(echo "$LINE" | cut -d'|' -f2)"
      echo "// WHY:  $(echo "$LINE" | cut -d'|' -f3)"
      if [ -n "$BEFORE" ] && cmp -s <(grep -v '^//\|^$' $BEFORE) <(grep -v '^//\|^$' $F); then
        echo "// NOTE: nothing changed in this model, you can skip this file"
      fi
      echo; } | sed 's/:  */: /' | fold -s -w 100 | sed '/^$/!{/^\/\//!s/^/\/\/       /}' > $OUT/tmp.txt
    cat $F >> $OUT/tmp.txt
    # a minimal before/after example at the end (text is in docs/pass-examples.txt)
    awk -v name="$NAME" '
      /^#/ || /^$/ { next }
      /^@@ /       { show = ($2 == name); if (show) { sub(/^[^|]*[|] /, "")
                       print "\n// ===== EXAMPLE: what this pass does (" $0 ") =====" }; next }
      show && /^(CONCEPT|BEFORE|AFTER|WHAT CHANGED|WHY IT CHANGED):/ { print "//" }      # empty line before each part
      show         { print "// " $0 }' docs/pass-examples.txt >> $OUT/tmp.txt
    mv $OUT/tmp.txt $F
    BEFORE=$F
  done
done
rm -f $OUT/tmp* $OUT/$MODEL.mlir

# add a star to the file names of the passes I have covered (the list is in docs/covered.txt)
for NAME in $(grep -v '^#' docs/covered.txt); do
  for F in $OUT/passes/*/*-${NAME}Pass.mlir; do
    if [ -e $F ]; then mv $F ${F%.mlir}⭐.mlir; fi
  done
done

# add a 🌐 to the passes that are the same all over IREE (the list is in docs/global-passes.txt)
for NAME in $(grep -v '^#' docs/global-passes.txt); do
  for F in $OUT/passes/*/*-${NAME}{Pass,}{,⭐}.mlir; do
    if [ -e $F ]; then mv $F ${F%.mlir}🌐.mlir; fi
  done
done

# add a 🔑 to the important passes I have not covered yet (marked "KEY" in docs/pass-comments.txt)
for NAME in $(grep '| KEY\.' docs/pass-comments.txt | cut -d' ' -f1); do
  for F in $OUT/passes/*/*-${NAME}Pass.mlir; do
    if [ -e $F ]; then mv $F ${F%.mlir}🔑.mlir; fi
  done
done

# more marks: 💻 only for CPU, 🎮 only for CUDA, 💤 changed nothing in this model
for F in $OUT/passes/*/*.mlir; do
  MARK=
  case $F in *-LLVMCPU*) MARK=💻 ;; *-LLVMGPU*) MARK=🎮 ;; esac
  if grep -q "^// NOTE: nothing changed" $F; then MARK=${MARK}💤; fi
  if [ -n "$MARK" ]; then mv $F ${F%.mlir}$MARK.mlir; fi
done

# ❓ I have a question about this pass (the list is in docs/questions.txt)
for NAME in $(grep -v '^#' docs/questions.txt | cut -d'|' -f1); do
  for F in $OUT/passes/*/*-${NAME}Pass*.mlir; do
    if [ -e $F ]; then mv $F ${F%.mlir}❓.mlir; fi
  done
done

# 3. Run it, logging every runtime step
$TOOLS/iree-run-module --module=$OUT/model.vmfb --device=$DEVICE $RUN \
  --trace_execution --print_statistics > $OUT/result.txt 2> $OUT/runtime.log

# 4. Show the main stages (long lines are cut)
echo "========== FLOW ==========";   cut -c1-180 $OUT/phases/*.6.flow.mlir
echo "========== STREAM ========"; cut -c1-180 $OUT/phases/*.7.stream.mlir
echo "========== CODEGEN: tile sizes and workgroup count =========="
grep -ohE "distribution = \[[^]]*\]|lowering_config<\{.*\}>|workgroup_size = \[[^]]*\]" $OUT/phases/*.9.*.mlir
grep -hE "executable.export public|hal.return" $OUT/phases/*.10.*.mlir | cut -c1-110
echo "========== HAL ==========";    cut -c1-180 $OUT/phases/*.11.hal.mlir
echo "========== RUNTIME (HAL calls only) =========="; grep "@hal\." $OUT/runtime.log | cut -c1-180
echo "========== RESULT =========="; cut -c1-150 $OUT/result.txt
echo; echo "All files are in $OUT/"
