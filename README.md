# WinSCP Windows Terminal

Batch launcher for opening a WinSCP session in Windows Terminal with:

- OpenSSH keys, including extensionless sibling keys next to `.ppk` files
- password fallback through `sshpass.exe` when available
- interactive `ssh` fallback otherwise

WinSCP integration string:

```text
"<drive>:\<Path_to_file>\WinSCP_WindowsTerminal.bat" "!K" !U@!@ !# !/ "!N" "!P"
```
