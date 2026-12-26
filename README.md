# fes.nvim

在 Neovim 中通过菜单选择文件编码。打开文件看到乱码时，可以换一种编码重新读取。文字显示正常、需要换一种编码保存时，可以指定下次写入使用的编码。

插件使用 Neovim 内置的 `vim.ui.select`，无需额外安装选择器。

## 命令

| 命令                           | 适用场景                         | 选中编码后的行为                                                            |
| ------------------------------ | -------------------------------- | --------------------------------------------------------------------------- |
| `:FileEncodingSelectorReload`  | 打开文件后出现乱码               | **丢弃当前缓冲区未保存的修改**，按所选编码从磁盘重新读取文件                |
| `:FileEncodingSelectorConvert` | 文字显示正常，需要换一种编码保存 | 保留当前编辑内容，只修改当前缓冲区的 `fileencoding`，执行 `:w` 后才写入磁盘 |

两个命令都不会自动保存。取消选择不会改变文件内容或编码设置。

### 示例：将 GBK 文件保存为 UTF-8

1. 如果打开文件后出现乱码，先确认没有需要保留的未保存修改，再执行 `:FileEncodingSelectorReload`，选择 `gbk`。如果文字已正常显示，直接进行下一步。
2. 确认中文显示正确后，执行 `:FileEncodingSelectorConvert`，选择 `utf-8`。
3. 执行 `:w` 保存文件。

可以随时执行 `:setlocal fileencoding?` 查看当前缓冲区的编码设置。转换后、保存前，这里显示的是下次写入使用的编码。

## 安装

### 使用 lazy.nvim

将以下插件配置加入 lazy.nvim 的插件列表。首次执行任一命令时，lazy.nvim 会加载插件并调用 `setup()`。

```lua
{
  "Shuheng-Zhang/fes.nvim",
  cmd = { "FileEncodingSelectorReload", "FileEncodingSelectorConvert" },
  opts = {},
}
```

## 配置

以下为默认配置。使用 lazy.nvim 时，将需要修改的选项写入 `opts`。直接使用 `init.lua` 时，将选项表传给 `require("fes").setup()`。

```lua
{
  encodings = {
    "utf-8",
    "gb2312",
    "gb18030",
    "gbk",
    "big5",
    "euc-jp",
    "shift_jis",
    "iso-8859-1",
  },
  notify = true,
}
```

- `encodings` 决定两个菜单中的候选编码及显示顺序。自定义列表会替换整个默认列表。可用编码取决于本机 Neovim 的编码转换支持，详见 `:help encoding-names`。
- `notify` 控制操作成功后的通知。设为 `false` 可关闭成功提示。
