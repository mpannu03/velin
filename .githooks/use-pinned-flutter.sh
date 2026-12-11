# Sourced by the hooks (not a hook itself). When FVM has linked the pinned
# SDK (.fvmrc) at .fvm/flutter_sdk, run flutter and dart from it, so the
# hooks check with the same version as CI even if another Flutter is first
# on PATH. Without FVM the hooks use whatever flutter is on PATH.
if [ -x .fvm/flutter_sdk/bin/flutter ]; then
  PATH="$PWD/.fvm/flutter_sdk/bin:$PATH"
  export PATH
fi
