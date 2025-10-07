#!/usr/bin/env bash
set -e

# Injected by Kubernetes ConfigMap / default fallback
AUTHOR_NAME="${AUTHOR_NAME:-Sathish Krishnan}"
DB_COUNTER="${DB_COUNTER:-0}"

echo "Rendering index.html for AUTHOR_NAME=${AUTHOR_NAME}, DB_COUNTER=${DB_COUNTER}"

# Replace placeholders in index.html.template
if [ -f index.html.template ]; then
  export AUTHOR_NAME DB_COUNTER
  envsubst '${AUTHOR_NAME} ${DB_COUNTER}' < index.html.template > index.html
else
  echo "Template not found, skipping substitution"
fi

exec "$@"

