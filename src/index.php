<?php
require __DIR__ . '/lib/cve.php';
$cves = cve_liste();
$rt = runtime_info();
?>
<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<title>PHP2Shell – laboratoire SBOM Sentinel</title>
<style>
body { font-family: sans-serif; max-width: 52rem; margin: 2rem auto; padding: 0 1rem; line-height: 1.5; }
.cve { border: 1px solid #ccc; border-radius: 6px; padding: 1rem; margin: 1rem 0; }
.critique { border-color: #b00020; }
table { border-collapse: collapse; }
td, th { border: 1px solid #ccc; padding: .25rem .6rem; text-align: left; }
</style>
</head>
<body>
<h1 id="titre">PHP2Shell : exécution de code à distance dans PHP</h1>
<p id="intro">Cette page est servie par un vrai PHP. Elle sert de cible de test à SBOM Sentinel : elle ne doit jamais être exposée sur Internet.</p>

<h2>Environnement d'exécution</h2>
<table id="runtime">
<tr><th>Version de PHP</th><td id="php-version"><?= h($rt['php']) ?></td></tr>
<tr><th>SAPI</th><td id="php-sapi"><?= h($rt['sapi']) ?></td></tr>
<tr><th>Fichier php.ini</th><td id="php-ini"><?= h(($rt['ini_file'] . $rt['ini_scanned']) === '' ? '(aucun)' : trim($rt['ini_file'] . ' ' . $rt['ini_scanned'])) ?></td></tr>
<tr><th>display_errors</th><td id="php-display-errors"><?= h($rt['display_errors']) ?></td></tr>
<tr><th>log_errors</th><td id="php-log-errors"><?= h($rt['log_errors']) ?></td></tr>
</table>

<h2>Vulnérabilités présentées</h2>
<?php foreach ($cves as $cve): ?>
<div class="cve <?= cve_niveau($cve['cvss']) ?>" id="<?= h($cve['id']) ?>">
<h3><?= h(cve_libelle('Vulnérabilité', $cve['id'])) ?> : <?= h($cve['titre']) ?></h3>
<p>Score CVSS : <strong><?= h($cve['cvss']) ?></strong> (<?= h(cve_niveau($cve['cvss'])) ?>)</p>
<p><?= h(cve_resume_court($cve)) ?></p>
<p>Corrigée à partir de : <?= h(cve_versions_corrigees($cve)) ?></p>
</div>
<?php endforeach; ?>

<h2>Que faut-il corriger ?</h2>
<p>PHP 7 ne reçoit plus de correctifs publics. Un changement de version vers une branche PHP 8 corrigée est nécessaire, et le code comme la configuration de PHP doivent suivre.</p>
</body>
</html>
