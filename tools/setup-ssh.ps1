# 370 -> 腾讯云 免密拉取通道：安装 370 的 SSH 公钥（管理员账户用 administrators_authorized_keys）
# 只写入公钥，不含任何私钥或密码。运行后打印主机指纹与 sshd 配置供核对。
$ErrorActionPreference = 'Stop'

$f = "$env:ProgramData\ssh\administrators_authorized_keys"
New-Item -ItemType Directory -Force -Path (Split-Path $f) | Out-Null
if (-not (Test-Path $f)) { New-Item -ItemType File -Path $f | Out-Null }

$k = 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILhtbuE3kSCeKddkV+IAGHtIDw+Rj/1P3efvm19uG8a3 370-to-tencent-ads-data-pull'
if (-not (Select-String -Path $f -SimpleMatch -Quiet $k)) { Add-Content -Path $f -Value $k }

# Windows OpenSSH 对管理员账户要求该文件权限严格：仅 Administrators 与 SYSTEM
icacls $f /inheritance:r /grant "Administrators:F" /grant "SYSTEM:F" | Out-Null

'=== HOST KEY FINGERPRINT ==='
ssh-keygen -lf "$env:ProgramData\ssh\ssh_host_ed25519_key.pub"

'=== AUTHORIZED KEYS ==='
Get-Content $f

'=== SSHD AUTH SETTINGS ==='
Select-String -Path "$env:ProgramData\ssh\sshd_config" -Pattern 'PasswordAuthentication', 'PubkeyAuthentication'

'=== SSHD SERVICE ==='
Get-Service sshd | Select-Object Status, StartType | Format-List

'=== DONE ==='
