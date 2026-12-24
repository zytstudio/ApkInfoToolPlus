import 'dart:io';

enum HostArchitecture { x64, arm64, other }

HostArchitecture _detectHostArchitecture() {
  if (Platform.isWindows) {
    final arch = (Platform.environment['PROCESSOR_ARCHITECTURE'] ??
            Platform.environment['PROCESSOR_ARCHITEW6432'] ??
            '')
        .toLowerCase();
    if (arch == 'arm64') return HostArchitecture.arm64;
    if (arch == 'amd64' || arch == 'x86_64') return HostArchitecture.x64;
    return HostArchitecture.other;
  }

  try {
    final result = Process.runSync('uname', ['-m']);
    if (result.exitCode == 0) {
      final machine = (result.stdout as String).trim().toLowerCase();
      if (machine == 'aarch64' || machine == 'arm64') {
        return HostArchitecture.arm64;
      }
      if (machine == 'x86_64' || machine == 'amd64') {
        return HostArchitecture.x64;
      }
    }
  } catch (_) {
    // Fall back to inspecting the running executable below.
  }

  final executableArch = _detectElfArchitecture(Platform.resolvedExecutable);
  if (executableArch != null) return executableArch;

  return HostArchitecture.other;
}

HostArchitecture? _detectElfArchitecture(String executablePath) {
  RandomAccessFile? file;
  try {
    file = File(executablePath).openSync();
    final header = file.readSync(20);
    if (header.length < 20 ||
        header[0] != 0x7f ||
        header[1] != 0x45 ||
        header[2] != 0x4c ||
        header[3] != 0x46) {
      return null;
    }
    final machine = header[18] | (header[19] << 8);
    if (machine == 0xb7) return HostArchitecture.arm64; // EM_AARCH64
    if (machine == 0x3e) return HostArchitecture.x64; // EM_X86_64
  } catch (_) {
    // Ignore and report unknown architecture.
  } finally {
    try {
      file?.closeSync();
    } catch (_) {}
  }
  return null;
}

final HostArchitecture _currentHostArchitecture = _detectHostArchitecture();

HostArchitecture get currentHostArchitecture => _currentHostArchitecture;

bool get isLinuxArm64 =>
    Platform.isLinux && _currentHostArchitecture == HostArchitecture.arm64;

Future<void> openFileInExplorer(String filePath) async {
  if (Platform.isWindows) {
    // Windows: 使用 explorer.exe /select 命令选中文件
    await Process.run('explorer.exe', ['/select,', filePath]);
  } else if (Platform.isMacOS) {
    // macOS: 使用 open -R 命令选中文件
    await Process.run('open', ['-R', filePath]);
  } else if (Platform.isLinux) {
    // Linux: 尝试使用 xdg-open 打开目录
    final directory = File(filePath).parent.path;
    await Process.run('xdg-open', [directory]);
  }
}

Future<void> openDirectoryInExplorer(String directoryPath) async {
  if (Platform.isWindows) {
    await Process.run('explorer.exe', [directoryPath]);
  } else if (Platform.isMacOS) {
    await Process.run('open', [directoryPath]);
  } else if (Platform.isLinux) {
    await Process.run('xdg-open', [directoryPath]);
  }
}
