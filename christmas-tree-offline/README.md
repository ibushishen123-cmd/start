# 拾光圣诞 · 离线固定版 v1.0.0

基于上一版视频效果复现，固定上游源码与所有运行依赖。下载并完整解压后可以断开互联网使用，包括摄像头手势识别。

## 本地启动

Windows 双击 `start.cmd`。自动打开 `http://localhost:18765/`（端口占用时自动换端口）。保留启动窗口，关闭窗口停止服务。

无需安装 Node.js、Python 或 npm 包，使用 Windows 自带的 PowerShell。启动器只对本次运行使用脚本执行参数，不修改系统执行策略。请用 Chrome 或 Edge，首次点击“手势”时允许使用摄像头。

不要直接双击 index.html。localhost 是本机回环地址，断网也可以访问。

其他系统可使用已安装的 Node.js 执行 `node server.cjs`，或通过任意支持 WASM MIME 的本地静态 HTTP 服务器打开。

## 操作

- 上传自己的照片：左侧“放入我的照片”或顶部“照片”；初始提供三张示例图，最多共十张，可在照片面板删除。
- 0 圣诞树，1 爱心，2 五角星，3 雪花，4 花环，5 星云，6 MERRY。
- 拖拽旋转，滚轮缩放，空格切换聚散，H 净屏，Esc 收起照片。
- 手势：握拳成树／关闭照片；四指花环；五指星云；OK 打开最近照片；捏合缩放／抓取照片。
- 合成音乐、灯带、星光、照片金框和所有模型在本机运行。照片与摄像头画面不上传。
- 上传照片刷新后不保留。文字及调节设置保存在浏览器本地。

## 固定版本

上游：[2766792840/christmas-tree-gesture](https://github.com/2766792840/christmas-tree-gesture)，提交 `bedd4c8a64d7048d137ca3df6fd7a80844524d30`，源文件 `legacy/v1/index.html`，MIT 授权。

Three.js 固定 0.160.0，MediaPipe Tasks Vision 固定 0.10.14，手部模型固定 float16/1。版本及 SHA256 见 VERSION.json、SHA256SUMS.txt。不会访问 CDN 或自动更新。

本目录为视频效果的改造版本，并未确认是视频原作者的同一份源码。保留原项目、Three.js 与 MediaPipe 的许可证；不含视频中的人物、照片、水印或原配乐。

## 文件

`index.html` 为可编辑源码；`vendor/` 包含 Three.js、MediaPipe 的 JS、SIMD／非 SIMD WASM 和手势模型。所有这些文件都必须一起保留。

真实摄像头的效果取决于设备、照明和浏览器。未提供摄像头的电脑仍可使用鼠标与键盘。
