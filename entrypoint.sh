#!/bin/bash
set -e

# Start cron in background
service cron start

# Start Apache in foreground
exec apache2-foreground
