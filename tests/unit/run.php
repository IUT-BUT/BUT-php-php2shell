<?php
// Tests unitaires sans dépendance externe. Exécutés avec le PHP de l'image construite.
// Usage : php tests/unit/run.php
require __DIR__ . '/../../src/lib/cve.php';

$echecs = 0;
$total = 0;

function verifier($nom, $attendu, $obtenu)
{
    global $echecs, $total;
    $total++;
    if ($attendu === $obtenu) {
        echo "ok   $nom\n";
        return;
    }
    $echecs++;
    echo "FAIL $nom : attendu " . var_export($attendu, true) . ", obtenu " . var_export($obtenu, true) . "\n";
}

// cve_liste
$liste = cve_liste();
verifier('liste: 3 CVE', 3, count($liste));
verifier('liste: première CVE', 'CVE-2026-109618', $liste[0]['id']);
verifier('liste: deuxième CVE', 'CVE-2026-109619', $liste[1]['id']);

// cve_niveau
verifier('niveau: 9.2 critique', 'critique', cve_niveau(9.2));
verifier('niveau: 7.5 élevé', 'élevé', cve_niveau(7.5));
verifier('niveau: 4.0 modéré', 'modéré', cve_niveau(4.0));
verifier('niveau: 0 inconnu', 'inconnu', cve_niveau(0));
verifier('niveau: N/A inconnu', 'inconnu', cve_niveau('N/A'));

// cve_libelle
verifier('libelle', 'Vulnérabilité CVE-2026-109618', cve_libelle('Vulnérabilité', 'CVE-2026-109618'));

// cve_versions_corrigees
verifier('versions corrigées', '8.2.35, 8.3.36, 8.4.27, 8.5.12', cve_versions_corrigees($liste[0]));

// cve_resume_court
verifier('résumé absent', 'Résumé non disponible.', cve_resume_court($liste[2]));
verifier('résumé tronqué à 200', true, mb_strlen(cve_resume_court($liste[0]), 'UTF-8') <= 200);

// h
verifier('échappement HTML', '&lt;b&gt;', h('<b>'));

// runtime_info
$rt = runtime_info();
verifier('runtime: version = PHP_VERSION', PHP_VERSION, $rt['php']);
verifier('runtime: major entier', true, is_int($rt['php_major']));

echo "\n$total tests, $echecs échec(s)\n";
exit($echecs === 0 ? 0 : 1);
