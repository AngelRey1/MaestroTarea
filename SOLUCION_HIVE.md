# 🔧 Solución al Error de Hive

## ❌ Error Actual:
```
HiveError: Cannot read, unknown typeId: 32. Did you forget to register an adapter?
```

## 🔍 Causa:
Hay datos corruptos de Hive de versiones anteriores del código que tienen un `typeId` diferente al actual.

## ✅ Solución Rápida:

### Opción 1: Desinstalar la App Manualmente (RECOMENDADO)
1. En tu teléfono Android, mantén presionado el ícono de **Smart Task Manager**
2. Selecciona **Desinstalar** o arrastra a "Desinstalar"
3. Confirma la desinstalación
4. Ejecuta de nuevo: `flutter run -d 805f03d37d75 --flavor development -t lib/main_development.dart`

### Opción 2: Limpiar Datos de la App
1. Ve a **Configuración** → **Aplicaciones**
2. Busca **Smart Task Manager (dev)**
3. Toca **Almacenamiento**
4. Toca **Borrar datos**
5. Ejecuta de nuevo la app

### Opción 3: Usar adb (si está disponible)
```bash
flutter install --uninstall-only -d 805f03d37d75
flutter run -d 805f03d37d75 --flavor development -t lib/main_development.dart
```

## 📝 Por Qué Sucede:

Durante el desarrollo, cambiamos el adaptador de Hive varias veces:
- Primera versión: `typeId: 0` sin `adapterName`
- Segunda versión: `typeId: 0` con `adapterName: 'TaskModelAdapter'`

Los archivos de Hive anteriores tienen un formato incompatible con el adaptador actual.

## ✅ Estado Actual del Código:

El código está correctamente configurado con:
- ✅ `@HiveType(typeId: 0, adapterName: 'TaskModelAdapter')`
- ✅ `Hive.registerAdapter(TaskModelAdapter())`
- ✅ Manejo de errores en `TasksLocalDataSource.create()`

**Solo necesitas limpiar los datos antiguos una vez.**
