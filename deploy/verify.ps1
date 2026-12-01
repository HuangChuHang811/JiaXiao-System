param(
    [string]$BaseUrl = "http://localhost:8080/JiaXiao",
    [int]$TimeoutSec = 10
)

$ErrorActionPreference = "Stop"

Write-Host "==> 1/3 应用健康检查: $BaseUrl/login"
$resp = Invoke-WebRequest -UseBasicParsing -Uri "$BaseUrl/login" -TimeoutSec $TimeoutSec
if ($resp.StatusCode -ne 200) {
    throw "应用返回 HTTP $($resp.StatusCode)"
}
Write-Host "    OK HTTP $($resp.StatusCode)"

Write-Host "==> 2/3 容器状态"
docker compose ps
if ($LASTEXITCODE -ne 0) {
    throw "docker compose ps 执行失败"
}

Write-Host "==> 3/3 数据库连通性"
docker compose exec -T db sh -c 'mysql -u"$MYSQL_USER" -p"$MYSQL_PASSWORD" "$MYSQL_DATABASE" -e "SELECT COUNT(*) AS student_count FROM student;"'
if ($LASTEXITCODE -ne 0) {
    throw "数据库检查失败，请查看 docker compose logs db"
}

Write-Host "验证通过：应用与数据库均可用"
