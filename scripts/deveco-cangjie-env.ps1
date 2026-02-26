$env:DEVECO_SDK_HOME = "C:/Program Files/Huawei/DevEco Studio/sdk"
$env:DEVECO_CANGJIE_HOME = "C:/Users/niuqi/.cangjie-sdk/6.0/cangjie"
$env:DEVECO_OH_NATIVE_HOME = "C:/Program Files/Huawei/DevEco Studio/sdk/default/openharmony/native"
$env:CANGJIE_HOME = "C:/Users/niuqi/.cangjie-sdk/6.0/cangjie/build-tools"
$env:JAVA_HOME = "C:/Program Files/Huawei/DevEco Studio/jbr"
$env:NODE_HOME = "C:/Program Files/Huawei/DevEco Studio/tools/node"

$env:AARCH64_KIT_LIBS = "C:/Users/niuqi/.cangjie-sdk/6.0/cangjie/api/lib/linux_ohos_aarch64_cjnative/kit"
$env:AARCH64_LIBS = "C:/Users/niuqi/.cangjie-sdk/6.0/cangjie/api/lib/linux_ohos_aarch64_cjnative/ohos"
$env:AARCH64_MACRO_LIBS = "C:/Users/niuqi/.cangjie-sdk/6.0/cangjie/api/macro/ohos"
$env:X86_64_LIBS = "C:/Users/niuqi/.cangjie-sdk/6.0/cangjie/api/lib/x86_64-w64-mingw32/ohos"
$env:X86_64_MACRO_LIBS = "C:/Users/niuqi/.cangjie-sdk/6.0/cangjie/api/macro/ohos"

$prependPath = @(
  "$env:JAVA_HOME/bin",
  "$env:NODE_HOME",
  "$env:CANGJIE_HOME/bin",
  "$env:CANGJIE_HOME/tools/bin",
  "$env:CANGJIE_HOME/tools/lib",
  "$env:CANGJIE_HOME/runtime/lib/windows_x86_64_cjnative"
) -join ";"

$env:Path = "$prependPath;$env:Path"
