# Laboratoire SBOM Sentinel - projet PHP2Shell (état vulnérable initial)
# CVE-2026-109618 / CVE-2026-109619. Ne jamais publier cette image sur un registre public.
FROM php:7.3.11-apache

COPY docker/apache-php2shell.conf /etc/apache2/conf-available/php2shell.conf
RUN a2enconf php2shell

COPY src/ /var/www/html/
