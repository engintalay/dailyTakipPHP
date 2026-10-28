<?php
require __DIR__ . '/config.php';
require __DIR__ . '/includes/db.php';
$d=json_decode(file_get_contents("data/daily_notes.json"),true);
$missing=array();
foreach($d as $n){
    $exists=db_pdo_get_daily_note_by_id($n['id']);
    if(!$exists) $missing[]=$n['id'];
}
echo "missing=".count($missing)."\n";
foreach(array_slice($missing,0,10) as $m) echo "$m\n";
