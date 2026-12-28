# Gera codigo.bin: a chave das musicas protegida por um codigo de 10 numeros. O codigo fica em codigo.txt, fora do GitHub.
$p = $PSScriptRoot
$rng = [Security.Cryptography.RandomNumberGenerator]::Create()
if (Test-Path "$p\codigo.txt") { $cod = [IO.File]::ReadAllText("$p\codigo.txt").Trim() -replace '\D','' }
else {
  $cod = ''; $um = New-Object byte[] 1
  while ($cod.Length -lt 10) { $rng.GetBytes($um); if ($um[0] -lt 250) { $cod += [string]($um[0] % 10) } }
  [IO.File]::WriteAllText("$p\codigo.txt", $cod)
}
$sal = New-Object byte[] 16; $rng.GetBytes($sal)
$d = New-Object Security.Cryptography.Rfc2898DeriveBytes($cod, $sal, 300000, [Security.Cryptography.HashAlgorithmName]::SHA256)
$aes = [Security.Cryptography.Aes]::Create(); $aes.Mode = 'CBC'; $aes.Padding = 'PKCS7'; $aes.Key = $d.GetBytes(32); $aes.GenerateIV()
$t = [Text.Encoding]::UTF8.GetBytes('CIFRAS:' + [IO.File]::ReadAllText("$p\chave.txt").Trim())
$c = $aes.CreateEncryptor().TransformFinalBlock($t, 0, $t.Length)
[IO.File]::WriteAllBytes("$p\codigo.bin", [byte[]]($sal + $aes.IV + $c))
"codigo.bin pronto"
