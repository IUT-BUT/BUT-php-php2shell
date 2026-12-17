<?php
// Bibliothèque de la page pédagogique PHP2Shell.
// Ce code fonctionne sous PHP 7.2 sans aucun avertissement.

/**
 * Liste des CVE présentées par la page.
 * Un CVSS « N/A » signifie que le score n'est pas vérifié dans ce laboratoire.
 */
function cve_liste()
{
    return [
        [
            'id'       => 'CVE-2026-109618',
            'titre'    => 'RCE via corruption mémoire (OOM)',
            'cvss'     => 9.2,
            'resume'   => 'Après une erreur de mémoire insuffisante, la mémoire de requête reste dans un état incohérent. Le nettoyage de la requête suivante peut exécuter du code.',
            'corriges' => ['8.2.35', '8.3.36', '8.4.27', '8.5.12'],
        ],
        [
            'id'       => 'CVE-2026-109619',
            'titre'    => 'RCE via état global périmé',
            'cvss'     => 9.2,
            'resume'   => 'Un état global pointe vers de la mémoire de requête déjà libérée. Une requête ultérieure lit cet état avant son initialisation.',
            'corriges' => ['8.2.35', '8.3.36', '8.4.27', '8.5.12'],
        ],
        [
            'id'       => 'CVE-2026-115560',
            'titre'    => 'CVE associée (hors périmètre du test)',
            'cvss'     => 'N/A',
            'resume'   => null,
            'corriges' => ['8.2.36', '8.3.37', '8.4.28', '8.5.13'],
        ],
    ];
}

/** Échappe une valeur pour l'affichage HTML. */
function h($valeur)
{
    return htmlspecialchars($valeur, ENT_QUOTES, 'UTF-8');
}

/** Libellé d'une CVE. Le préfixe est optionnel, l'identifiant obligatoire. */
function cve_libelle($prefixe = 'Vulnérabilité', $id)
{
    return $prefixe . ' ' . $id;
}

/** Niveau de criticité d'après le score CVSS. */
function cve_niveau($score)
{
    if ($score == 0) {
        return 'inconnu';
    }
    if ($score >= 9) {
        return 'critique';
    }
    if ($score >= 7) {
        return 'élevé';
    }
    return 'modéré';
}

/** Résumé en capitales, tronqué à 200 caractères. */
function cve_resume_court($cve)
{
    $texte = trim($cve['resume']);
    if ($texte === '') {
        return 'Résumé non disponible.';
    }
    return mb_substr($texte, 0, 200, 'UTF-8');
}

/** Versions corrigées, séparées par une virgule. */
function cve_versions_corrigees($cve)
{
    return implode($cve['corriges'], ', ');
}

/** Informations d'exécution PHP, partagées par la page et par /version. */
function runtime_info()
{
    $ini = php_ini_loaded_file();
    $scannes = php_ini_scanned_files();
    return [
        'php'             => PHP_VERSION,
        'php_major'       => PHP_MAJOR_VERSION,
        'sapi'            => PHP_SAPI,
        'ini_file'        => $ini === false ? '' : $ini,
        'ini_scanned'     => $scannes === false ? '' : str_replace([",
", "
"], ['|', ''], trim($scannes)),
        'display_errors'  => ini_get('display_errors'),
        'log_errors'      => ini_get('log_errors'),
        'error_reporting' => error_reporting(),
        'e_all'           => E_ALL,
    ];
}
