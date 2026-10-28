<?php
// GEÇİCİ tanılama dosyası - test sonrası silin
echo "PHP SAPI: " . php_sapi_name() . "\n";
echo "PHP Version: " . phpversion() . "\n";
echo "pdo_pgsql: " . (extension_loaded('pdo_pgsql') ? 'YÜKLÜ' : 'YÜKLÜ DEĞİL') . "\n";
echo "pgsql: " . (extension_loaded('pgsql') ? 'YÜKLÜ' : 'YÜKLÜ DEĞİL') . "\n";
echo "PDO drivers: " . implode(', ', PDO::getAvailableDrivers()) . "\n";
echo "Loaded ini: " . php_ini_loaded_file() . "\n";
echo "Scan dir: " . php_ini_scanned_files() . "\n";
