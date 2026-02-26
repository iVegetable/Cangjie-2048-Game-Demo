# Cangjie 2048 (ArkUI)

基于仓颉 + ArkUI 的 2048 游戏示例，包含完整的滑动交互、分数系统、状态提示和基础动效。

## 功能特性

- 标准 4x4 2048 规则（移动、合并、胜负判断）
- 触摸滑动与按钮双输入
- 当前分数与历史最高分
- 动画效果
  - 滑动位移动画
  - 合并缩放反馈
  - 新方块出生缩放
- 游戏逻辑单元测试（含回归与随机不变量测试）

## 技术栈

- 仓颉语言（Cangjie）
- ArkUI（仓颉接口）
- DevEco Studio / hvigor

## 目录结构

- `entry/src/main/cangjie/index.cj`: UI 页面、手势处理、动画与状态管理
- `entry/src/main/cangjie/game_logic.cj`: 纯游戏逻辑（移动、合并、状态判断、动画轨迹）
- `entry/src/test/cangjie/game_logic_test.cj`: 本地测试用例
- `entry/src/test/cangjie/game_logic_under_test.cj`: 测试镜像逻辑文件
- `scripts/deveco-cangjie-env.ps1`: 本地构建环境变量脚本

## 环境要求

- DevEco Studio 6.0+
- Cangjie SDK 6.0+
- OpenHarmony 模拟器或真机
- Windows PowerShell

## 快速开始

### 1. 初始化环境变量

在项目根目录执行：

```powershell
. .\scripts\deveco-cangjie-env.ps1
```

`scripts/deveco-cangjie-env.ps1` 含本机路径配置，跨机器使用时请按实际安装路径调整。

### 2. 运行逻辑测试

```powershell
cd entry\src\test\cangjie
$env:COMPILE_CONDITION_ENTRY='APILevel_level=22'
cjpm test
```

### 3. 构建 HAP

```powershell
cd <project-root>
. .\scripts\deveco-cangjie-env.ps1
& "$env:DEVECO_SDK_HOME\..\tools\hvigor\bin\hvigorw.bat" --mode module -p module=entry@default -p product=default assembleHap
```

### 4. 部署到模拟器

```powershell
& "$env:DEVECO_SDK_HOME\default\openharmony\toolchains\hdc.exe" install -r "entry\build\default\outputs\default\entry-default-signed.hap"
& "$env:DEVECO_SDK_HOME\default\openharmony\toolchains\hdc.exe" shell aa start -a EntryAbility -b com.example.myapplication
```

## GitHub 发布前检查

- `cjpm test` 通过
- `assembleHap` 通过
- `.gitignore` 已忽略构建产物、IDE 临时文件和本地配置
- 不提交 `local.properties`、`.idea/`、`.hvigor/` 等本地文件

## 设计说明

`entry/src/test/cangjie/game_logic_under_test.cj` 是测试镜像文件。  
原因：本地测试包直接引用主包会引入 AbilityKit 依赖冲突，镜像可保证纯逻辑测试独立运行。
