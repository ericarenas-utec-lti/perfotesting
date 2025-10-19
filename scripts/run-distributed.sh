#!/bin/bash

echo "🚀 Starting distributed performance tests..."
echo "📁 Current directory: $(pwd)"

# Chequear si el plan de Jmeter existe
if [ ! -f "test-plans/main-test-plan.jmx" ]; then
    echo "❌ Error: test-plans/main-test-plan.jmx not found!"
    exit 1
fi

# Crear carpeta de resultados si no existe
mkdir -p results

# Correr Test de JMeter
jmeter -n -t test-plans/main-test-plan.jmx \
    -R load-gen-1.shoptech.com,load-gen-2.shoptech.com,load-gen-3.shoptech.com \
    -l results/distributed-results-$(date +%Y%m%d-%H%M%S).jtl \
    -e -o reports/html-dashboard \
    -q config/production.properties

echo "✅ Distributed tests completed!"
echo "📊 Report available at: reports/html-dashboard/index.html"