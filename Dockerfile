# Simple Nginx-based Counter app
FROM nginx:alpine

# Copy your static website files (from Scenario 1)
COPY website/ /usr/share/nginx/html/

# Expose default Nginx port
EXPOSE 80

# Environment variable placeholder (FIRST_NAME)
ENV FIRST_NAME="Sathish Krishnan"

# Replace placeholder in index.html dynamically (optional step)
CMD sh -c "sed -i \"s|{{FIRST_NAME}}|${FIRST_NAME}|g\" /usr/share/nginx/html/index.html && nginx -g 'daemon off;'"

