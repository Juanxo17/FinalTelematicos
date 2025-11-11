# PLAN DE PRUEBAS DE LOAD BALANCING - PROYECTO QUBO
**Universidad**: [Tu Universidad] | **Materia**: EDA2 | **Fecha**: Noviembre 2024

---

## 🎯 OBJETIVOS DE LA INVESTIGACIÓN

### Objetivo General
Evaluar y comparar el rendimiento de diferentes algoritmos de load balancing (Round Robin, Least Connections, IP Hash) en una aplicación web real utilizando métricas cuantificables de performance.

### Objetivos Específicos
1. **Establecer baseline** de rendimiento sin load balancing
2. **Comparar algoritmos** de balanceo en condiciones controladas
3. **Medir escalabilidad** horizontal con múltiples servidores
4. **Identificar configuración óptima** para diferentes tipos de carga
5. **Documentar comportamiento** bajo patrones de tráfico variables

### Hipótesis de Trabajo
- **H1**: Least Connections será superior para cargas desiguales
- **H2**: Escalabilidad horizontal mejorará throughput linealmente hasta saturación
- **H3**: Round Robin será más eficiente en cargas uniformes  
- **H4**: IP Hash mantendrá sesiones pero sacrificará balance de carga

---

## 🏗️ INFRAESTRUCTURA DE PRUEBAS

### Componentes del Sistema
- **Aplicación**: Qubo (React + Node.js + MongoDB Atlas)
- **Load Balancer**: NGINX (192.168.50.30)
- **Webservers**: Apache + PM2 (192.168.50.10, 192.168.50.20)
- **Testing Tool**: Artillery
- **Monitoreo**: PM2 logs, métricas de sistema

### Algoritmos a Evaluar
- **Round Robin**: Distribución secuencial equitativa
- **Least Connections**: Basado en conexiones activas
- **IP Hash**: Persistencia de sesión por IP

---

## 📋 ESCENARIOS DE PRUEBA

## ESCENARIO 1: BASELINE - SERVIDOR ÚNICO
**Objetivo**: Establecer métricas de referencia sin load balancing

### Configuraciones
- **1A**: Solo VM1 (192.168.50.10)
- **1B**: Solo VM2 (192.168.50.20)

### Métricas a Capturar
- Response Time (promedio, p95, p99)
- Throughput (requests/sec)
- Error Rate (%)
- CPU y Memory Usage

### Resultados

#### Prueba 1A - VM1 Únicamente
**Comando Artillery**: `artillery run baseline-vm1.yml`

**📊 Captura Artillery Dashboard:**
```
[ ] Screenshot del dashboard de Artillery mostrando métricas principales
```

**📈 Métricas Obtenidas:**
- Response Time Promedio: _____ ms
- Response Time P95: _____ ms  
- Response Time P99: _____ ms
- Throughput: _____ req/sec
- Error Rate: _____%
- CPU Usage VM1: _____%
- Memory Usage VM1: _____ MB

**📸 Capturas de Monitoreo:**
```
[ ] PM2 logs durante la prueba
[ ] htop/top mostrando uso de recursos
```

#### Prueba 1B - VM2 Únicamente
**Comando Artillery**: `artillery run baseline-vm2.yml`

**📊 Captura Artillery Dashboard:**
```
[ ] Screenshot del dashboard de Artillery mostrando métricas principales
```

**📈 Métricas Obtenidas:**
- Response Time Promedio: _____ ms
- Response Time P95: _____ ms
- Response Time P99: _____ ms
- Throughput: _____ req/sec
- Error Rate: _____%
- CPU Usage VM2: _____%
- Memory Usage VM2: _____ MB

**📸 Capturas de Monitoreo:**
```
[ ] PM2 logs durante la prueba
[ ] htop/top mostrando uso de recursos
```

---

## ESCENARIO 2: ROUND ROBIN (2 SERVIDORES)
**Objetivo**: Evaluar distribución equitativa de carga

### Configuración NGINX
```nginx
upstream backend_servers {
    server 192.168.50.10;
    server 192.168.50.20;
}
```

### Sub-escenarios de Carga

#### 2A: Carga Baja (10 usuarios concurrentes, 2 min)
**Comando Artillery**: `artillery run load-light-roundrobin.yml`

**📊 Captura Artillery Dashboard:**
```
[ ] Screenshot completo del dashboard con métricas de carga baja
```

**📈 Métricas:**
- Response Time Promedio: _____ ms
- Throughput: _____ req/sec
- Error Rate: _____%
- Distribución VM1/VM2: _____%/_____%

#### 2B: Carga Media (50 usuarios concurrentes, 5 min)
**Comando Artillery**: `artillery run load-medium-roundrobin.yml`

**📊 Captura Artillery Dashboard:**
```
[ ] Screenshot completo del dashboard con métricas de carga media
```

**📈 Métricas:**
- Response Time Promedio: _____ ms
- Throughput: _____ req/sec
- Error Rate: _____%
- Distribución VM1/VM2: _____%/_____%

#### 2C: Carga Alta (100 usuarios concurrentes, 10 min)
**Comando Artillery**: `artillery run load-heavy-roundrobin.yml`

**📊 Captura Artillery Dashboard:**
```
[ ] Screenshot completo del dashboard con métricas de carga alta
```

**📈 Métricas:**
- Response Time Promedio: _____ ms
- Throughput: _____ req/sec
- Error Rate: _____%
- Distribución VM1/VM2: _____%/_____%

#### 2D: Stress Test (200 usuarios concurrentes, 15 min)
**Comando Artillery**: `artillery run stress-roundrobin.yml`

**📊 Captura Artillery Dashboard:**
```
[ ] Screenshot del dashboard mostrando comportamiento bajo stress
```

**📈 Métricas:**
- Response Time Promedio: _____ ms
- Throughput: _____ req/sec
- Error Rate: _____%
- Punto de saturación: _____ usuarios

#### 2E: Spike Test (0→150→0 usuarios)
**Comando Artillery**: `artillery run spike-roundrobin.yml`

**📊 Captura Artillery Dashboard:**
```
[ ] Screenshot mostrando la curva de spike y recovery
```

**📈 Métricas:**
- Recovery Time: _____ segundos
- Peak Response Time: _____ ms
- Error Rate durante spike: _____%

---

## ESCENARIO 3: LEAST CONNECTIONS (2 SERVIDORES)
**Objetivo**: Evaluar balanceo inteligente basado en conexiones activas

### Configuración NGINX
```nginx
upstream backend_servers {
    least_conn;
    server 192.168.50.10;
    server 192.168.50.20;
}
```

### Comparativa con Round Robin

#### 3A: Carga Baja vs Round Robin
**Comando Artillery**: `artillery run load-light-leastconn.yml`

**📊 Captura Artillery Dashboard:**
```
[ ] Screenshot comparativo con métricas de Least Connections
```

**📈 Comparativa de Métricas:**
- **Round Robin**: _____ ms avg | **Least Conn**: _____ ms avg
- **Round Robin**: _____ req/sec | **Least Conn**: _____ req/sec
- **Mejora/Deterioro**: _____%

#### 3B: Carga Media vs Round Robin
**📊 Captura Artillery Dashboard:**
```
[ ] Screenshot comparativo con métricas de carga media
```

**📈 Comparativa de Métricas:**
- **Round Robin**: _____ ms avg | **Least Conn**: _____ ms avg
- **Round Robin**: _____ req/sec | **Least Conn**: _____ req/sec
- **Mejora/Deterioro**: _____%

#### 3C: Carga Alta vs Round Robin
**📊 Captura Artillery Dashboard:**
```
[ ] Screenshot comparativo con métricas de carga alta
```

**📈 Comparativa de Métricas:**
- **Round Robin**: _____ ms avg | **Least Conn**: _____ ms avg
- **Round Robin**: _____ req/sec | **Least Conn**: _____ req/sec
- **Mejora/Deterioro**: _____%

#### 3D: Stress Test vs Round Robin
**📊 Captura Artillery Dashboard:**
```
[ ] Screenshot comparativo bajo condiciones de stress
```

**📈 Análisis de Comportamiento:**
- **Distribución de carga más inteligente**: [ ] Sí / [ ] No
- **Mejor manejo de saturación**: [ ] Sí / [ ] No
- **Ventaja measurable**: _____%

---

## ESCENARIO 4: IP HASH (2 SERVIDORES)
**Objetivo**: Evaluar persistencia de sesión y consistencia

### Configuración NGINX
```nginx
upstream backend_servers {
    ip_hash;
    server 192.168.50.10;
    server 192.168.50.20;
}
```

### Pruebas de Consistencia

#### 4A: Consistencia de Ruteo por IP
**Comando Artillery**: `artillery run consistency-iphash.yml`

**📊 Captura Artillery Dashboard:**
```
[ ] Screenshot mostrando métricas de consistencia
```

**📈 Métricas de Consistencia:**
- **Misma IP → Mismo Servidor**: _____%
- **Distribución Total**: VM1: ____% | VM2: ____%
- **Sesiones Mantenidas**: _____%

#### 4B: Performance vs Otros Algoritmos
**📊 Capturas Comparativas:**
```
[ ] Round Robin vs IP Hash - Response Time
[ ] Least Conn vs IP Hash - Throughput
[ ] Comparativa de distribución de carga
```

**📈 Análisis Comparativo:**
- **Sacrificio en balance**: _____%
- **Ganancia en consistencia**: _____%
- **Trade-off aceptable**: [ ] Sí / [ ] No

---

## ESCENARIO 5: ESCALABILIDAD HORIZONTAL
**Objetivo**: Medir impacto de servidores adicionales

### 5A: Tres Servidores
**Configuración**: VM1 + VM2 + VM4

#### Round Robin con 3 Servidores
**📊 Captura Artillery Dashboard:**
```
[ ] Screenshot mostrando mejora con servidor adicional
```

**📈 Mejora Medida:**
- **2 Servidores**: _____ req/sec
- **3 Servidores**: _____ req/sec  
- **Mejora**: _____%

#### Least Connections con 3 Servidores
**📊 Captura Artillery Dashboard:**
```
[ ] Screenshot comparativo con distribución inteligente
```

#### IP Hash con 3 Servidores
**📊 Captura Artillery Dashboard:**
```
[ ] Screenshot mostrando distribución con sticky sessions
```

### 5B: Cuatro Servidores
**Configuración**: VM1 + VM2 + VM4 + VM5

**📈 Análisis de Escalabilidad:**
- **Mejora Linear**: [ ] Sí / [ ] No
- **Punto de Saturación**: _____ servidores
- **ROI de servidor adicional**: _____%

---

## 📊 CRITERIOS DE EVALUACIÓN

### Métricas Objetivo
| Métrica | Bueno | Aceptable | Crítico |
|---------|-------|-----------|---------|
| Response Time (avg) | < 300ms | < 500ms | < 1000ms |
| Response Time (p95) | < 600ms | < 1000ms | < 2000ms |
| Throughput | > 150 req/sec | > 100 req/sec | > 50 req/sec |
| Error Rate | < 0.5% | < 2% | < 5% |

---

## 📋 ANÁLISIS COMPARATIVO FINAL

### Resumen de Resultados por Algoritmo

#### Round Robin
**📈 Métricas Finales:**
- **Mejor caso**: _____ req/sec (_____ usuarios)
- **Response Time promedio**: _____ ms
- **Distribución de carga**: _____%
- **Punto de saturación**: _____ usuarios

**✅ Ventajas observadas:**
- [ ] Distribución perfectamente equitativa
- [ ] Simplicidad y predictibilidad
- [ ] Mejor performance en: _____

**❌ Desventajas identificadas:**
- [ ] No considera carga real de servidores
- [ ] Problemas en: _____

#### Least Connections
**📈 Métricas Finales:**
- **Mejor caso**: _____ req/sec (_____ usuarios)
- **Response Time promedio**: _____ ms
- **Adaptabilidad**: _____%
- **Punto de saturación**: _____ usuarios

**✅ Ventajas observadas:**
- [ ] Mejor adaptación a cargas desiguales
- [ ] Optimización automática
- [ ] Mejor performance en: _____

**❌ Desventajas identificadas:**
- [ ] Mayor complejidad computacional
- [ ] Problemas en: _____

#### IP Hash
**📈 Métricas Finales:**
- **Mejor caso**: _____ req/sec (_____ usuarios)
- **Response Time promedio**: _____ ms
- **Consistencia sesión**: _____%
- **Punto de saturación**: _____ usuarios

**✅ Ventajas observadas:**
- [ ] Perfecta consistencia de sesión
- [ ] Ideal para aplicaciones stateful
- [ ] Mejor performance en: _____

**❌ Desventajas identificadas:**
- [ ] Distribución potencialmente desigual
- [ ] Problemas en: _____

### Escalabilidad Horizontal

**📈 Resultados de Escalabilidad:**
```
1 Servidor:  _____ req/sec
2 Servidores: _____ req/sec (_____ x mejora)
3 Servidores: _____ req/sec (_____ x mejora)
4 Servidores: _____ req/sec (_____ x mejora)
```

**📊 Gráfica de Escalabilidad:**
```
[ ] Captura mostrando curva de escalabilidad por algoritmo
```

---

## � CONCLUSIONES Y RECOMENDACIONES

### Validación de Hipótesis

#### H1: Least Connections superior en cargas desiguales
**Resultado**: [ ] CONFIRMADA / [ ] RECHAZADA
**Evidencia**: _____

#### H2: Escalabilidad horizontal mejora throughput linealmente
**Resultado**: [ ] CONFIRMADA / [ ] RECHAZADA
**Punto de saturación**: _____ servidores

#### H3: Round Robin más eficiente en cargas uniformes
**Resultado**: [ ] CONFIRMADA / [ ] RECHAZADA
**Evidencia**: _____

#### H4: IP Hash mantiene sesiones sacrificando balance
**Resultado**: [ ] CONFIRMADA / [ ] RECHAZADA
**Trade-off medido**: _____%

### Recomendaciones por Escenario

**🎯 Para aplicaciones de propósito general:**
Algoritmo recomendado: _____
Justificación: _____

**🎯 Para aplicaciones con sesiones críticas:**
Algoritmo recomendado: _____
Justificación: _____

**🎯 Para máximo throughput:**
Algoritmo recomendado: _____
Configuración óptima: _____ servidores

**🎯 Para entornos con recursos limitados:**
Algoritmo recomendado: _____
Justificación: _____

### Configuración Óptima Identificada
- **Algoritmo**: _____
- **Número de servidores**: _____
- **Capacidad máxima**: _____ usuarios concurrentes
- **Response time esperado**: _____ ms
- **Throughput esperado**: _____ req/sec

---

**Elaborado por**: [Tu Nombre]  
**Universidad**: [Tu Universidad]  
**Materia**: Estructuras de Datos 2  
**Fecha de finalización**: _____