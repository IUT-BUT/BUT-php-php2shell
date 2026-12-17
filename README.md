# BUT-php-php2shell
Atelier CI/CD


```bash
docker build -t php2shell .
docker run -d --name php2shell -p 18080:80 php2shell
BASE_URL=http://localhost:18080 bash scripts/test-http.sh
BASE_URL=http://localhost:18080 bash scripts/verify-vulnerable.sh
docker run --rm -v "$PWD:/w" -w /w php2shell php tests/unit/run.php
```