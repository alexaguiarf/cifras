# Criptografa musicas-do-pai.json em musicas.bin. A chave fica em chave.txt, que nunca vai para o GitHub.
$p = $PSScriptRoot
$aes = [Security.Cryptography.Aes]::Create(); $aes.KeySize = 128; $aes.Mode = 'CBC'; $aes.Padding = 'PKCS7'
if (Test-Path "$p\chave.txt") {
  $t = [IO.File]::ReadAllText("$p\chave.txt").Trim()
  $aes.Key = [Convert]::FromBase64String($t.Replace('-','+').Replace('_','/') + '==')
} else {
  $aes.GenerateKey()
  [IO.File]::WriteAllText("$p\chave.txt", [Convert]::ToBase64String($aes.Key).TrimEnd('=').Replace('+','-').Replace('/','_'))
}
$aes.GenerateIV()
$b = [IO.File]::ReadAllBytes("$p\musicas-do-pai.json")
$c = $aes.CreateEncryptor().TransformFinalBlock($b, 0, $b.Length)
[IO.File]::WriteAllBytes("$p\musicas.bin", [byte[]]($aes.IV + $c))
"musicas.bin: $($c.Length + 16) bytes"
