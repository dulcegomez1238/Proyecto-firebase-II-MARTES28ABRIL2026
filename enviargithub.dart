import 'dart:io';

void main() async {
  print('========================================');
  print('🚀 AGENTE INTERACTIVO GITHUB - DART');
  print('========================================');

  // 1. Preguntar por el link del nuevo repositorio
  stdout.write('📂 1. Introduce el link del repositorio de GitHub: ');
  String? repoLink = stdin.readLineSync()?.trim();
  if (repoLink == null || repoLink.isEmpty) {
    print('❌ Error: El link del repositorio es obligatorio.');
    exit(1);
  }

  // 2. Preguntar por el commit
  stdout.write('💬 2. Introduce el mensaje del commit: ');
  String? commitMessage = stdin.readLineSync()?.trim();
  if (commitMessage == null || commitMessage.isEmpty) {
    print('❌ Error: El mensaje del commit es obligatorio.');
    exit(1);
  }

  // 3. Preguntar por el nombre de la rama (default main)
  stdout.write('🌿 3. Introduce el nombre de la rama [Enter para "main"]: ');
  String? branchName = stdin.readLineSync()?.trim();
  if (branchName == null || branchName.isEmpty) {
    branchName = 'main';
  }

  print('\n----------------------------------------');
  print('🛠️ Iniciando secuencia de comandos Git...');
  print('----------------------------------------\n');

  try {
    // Inicializar repositorio si no está inicializado
    await execute('git', ['init']);

    // Agregar todos los cambios
    await execute('git', ['add', '.']);

    // Realizar el commit
    // Nota: Si no hay cambios, el commit fallará. Agregamos una verificación simple.
    var status = await Process.run('git', ['status', '--porcelain']);
    if (status.stdout.toString().isEmpty) {
      print('⚠️ No hay cambios para realizar commit.');
    } else {
      await execute('git', ['commit', '-m', commitMessage]);
    }

    // Establecer la rama principal
    await execute('git', ['branch', '-M', branchName]);

    // Configurar el repositorio remoto
    // Si ya existe 'origin', lo actualizamos en lugar de dar error
    var checkRemote = await Process.run('git', ['remote', 'get-url', 'origin']);
    if (checkRemote.exitCode == 0) {
      print('🔄 El remote "origin" ya existe. Actualizando URL...');
      await execute('git', ['remote', 'set-url', 'origin', repoLink]);
    } else {
      await execute('git', ['remote', 'add', 'origin', repoLink]);
    }

    // Subir al repositorio
    print('📤 Subiendo archivos a GitHub...');
    bool pushSuccess = await execute('git', ['push', '-u', 'origin', branchName]);

    if (pushSuccess) {
      print('\n✅ ¡Proceso completado con éxito!');
      print('Tu código ya está en GitHub: $repoLink');
    } else {
      print('\n❌ El proceso falló al subir los archivos.');
      print('💡 Sugerencia: Verifica que tengas permisos en el repositorio o que tus credenciales de GitHub sean correctas.');
    }
  } catch (e) {
    print('\n❌ Error inesperado: $e');
  }
}

/// Función auxiliar para ejecutar comandos y mostrar salida
/// Retorna true si el comando fue exitoso (exitCode 0)
Future<bool> execute(String command, List<String> args) async {
  print('▶️ Ejecutando: $command ${args.join(' ')}');
  var result = await Process.run(command, args);
  
  if (result.stdout.toString().isNotEmpty) {
    stdout.write(result.stdout);
  }
  
  if (result.exitCode != 0) {
    stderr.write('❌ Error en comando "$command": ${result.stderr}');
    return false;
  }
  return true;
}
