# DriverRender

Независимый низкоуровневый RHI-пакет рендеринга на базе **WebGPU (`wgpu-native`)** для ECS-ядра **DriverCore** (**Zig 0.16.0**). Не зависит от оконных подсистем.

## Возможности

- Привязка любой нативной поверхности (`RenderSurfaceDesc`: Win32 `HWND`, Wayland, X11, Cocoa) через `attachSurface`, `resizeSurface`, `detachSurface`.
- Управление GPU-ресурсами с поколениями хэндлов: буферы (`vertex`, `index`, `uniform`, `storage`), текстуры и массивы текстур (`rgba8_unorm`, `bgra8_unorm`, `r8_unorm`), сэмплеры, WGSL-шейдеры, `BindGroup` и графические `Pipeline`.
- Единая очередь команд отрисовки `DrawItem` с сортировкой по `sort_key`, поддержкой `ScissorRect` и GPU Instancing в фазе `Render`.

## Сборка и подключение

```powershell
# Сборка render.dll и копирование wgpu_native.dll
zig build -Doptimize=ReleaseFast

# Подключение в зависимом проекте
zig fetch --save "git+https://github.com"
```
