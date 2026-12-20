import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';

class FileItem {
  final String id;
  final String name;
  final String category; // 'Pictures', 'Videos', 'Documents', 'Downloads', 'Music'
  final String meta;
  final IconData icon;
  final Color color;
  final bool isDeviceFile;
  final String? path;

  FileItem({
    required this.id,
    required this.name,
    required this.category,
    required this.meta,
    required this.icon,
    required this.color,
    this.isDeviceFile = false,
    this.path,
  });
}

class LocalFileScanner {
  static final Map<String, List<String>> categoryPaths = {
    'Pictures': [
      '/storage/emulated/0/Pictures',
      '/storage/emulated/0/DCIM',
      '/storage/emulated/0/DCIM/Camera',
      '/storage/emulated/0/Download',
      '/sdcard/Pictures',
      '/sdcard/DCIM',
    ],
    'Videos': [
      '/storage/emulated/0/Movies',
      '/storage/emulated/0/DCIM/Camera',
      '/storage/emulated/0/DCIM',
      '/storage/emulated/0/Download',
      '/sdcard/Movies',
    ],
    'Documents': [
      '/storage/emulated/0/Documents',
      '/storage/emulated/0/Download',
      '/sdcard/Documents',
    ],
    'Downloads': [
      '/storage/emulated/0/Download',
      '/sdcard/Download',
    ],
    'Music': [
      '/storage/emulated/0/Music',
      '/storage/emulated/0/Download',
      '/sdcard/Music',
    ],
  };

  static final Map<String, List<String>> extensions = {
    'Pictures': ['.jpg', '.jpeg', '.png', '.webp', '.gif', '.heic', '.bmp'],
    'Videos': ['.mp4', '.mkv', '.avi', '.mov', '.3gp', '.webm'],
    'Documents': ['.pdf', '.doc', '.docx', '.txt', '.ppt', '.pptx', '.xls', '.xlsx', '.csv'],
    'Music': ['.mp3', '.wav', '.m4a', '.aac', '.flac', '.ogg'],
    'Downloads': [], // matches any file
  };

  static Future<List<FileItem>> scanCategory(String category) async {
    final List<FileItem> result = [];
    final List<String> paths = categoryPaths[category] ?? ['/storage/emulated/0/Download'];
    final List<String> ext = extensions[category] ?? [];

    for (final pathStr in paths) {
      try {
        final dir = Directory(pathStr);
        if (await dir.exists()) {
          final List<FileSystemEntity> entities = dir.listSync(recursive: true);
          for (final entity in entities) {
            if (entity is File) {
              final fileName = entity.path.split(Platform.pathSeparator).last;
              if (fileName.startsWith('.')) continue;

              final lowerName = fileName.toLowerCase();
              bool match = ext.isEmpty;
              if (!match) {
                for (final e in ext) {
                  if (lowerName.endsWith(e)) {
                    match = true;
                    break;
                  }
                }
              }

              if (match) {
                try {
                  final stat = entity.statSync();
                  final sizeKb = (stat.size / 1024).round();
                  final sizeStr = sizeKb > 1024
                      ? '${(sizeKb / 1024).toStringAsFixed(1)} MB'
                      : '$sizeKb KB';

                  IconData icon;
                  Color color;

                  if (category == 'Pictures') {
                    icon = Icons.image_rounded;
                    color = const Color(0xFF22C55E);
                  } else if (category == 'Videos') {
                    icon = Icons.videocam_rounded;
                    color = const Color(0xFFEF4444);
                  } else if (category == 'Documents') {
                    icon = Icons.description_rounded;
                    color = const Color(0xFF3B82F6);
                  } else if (category == 'Music') {
                    icon = Icons.audiotrack_rounded;
                    color = const Color(0xFF8B5CF6);
                  } else {
                    icon = Icons.download_rounded;
                    color = const Color(0xFFF59E0B);
                  }

                  result.add(FileItem(
                    id: entity.path,
                    name: fileName,
                    category: category,
                    meta: '$sizeStr · ${stat.modified.day}/${stat.modified.month}/${stat.modified.year}',
                    icon: icon,
                    color: color,
                    isDeviceFile: true,
                    path: entity.path,
                  ));
                } catch (_) {
                  // Ignore stat errors for individual inaccessible files
                }
              }
            }
          }
        }
      } catch (_) {
        // Permission or path missing
      }
    }
    return result;
  }

  static Future<List<FileItem>> scanAllCategories() async {
    final List<FileItem> all = [];
    for (final cat in ['Pictures', 'Videos', 'Documents', 'Downloads', 'Music']) {
      final items = await scanCategory(cat);
      all.addAll(items);
    }
    all.sort((a, b) => b.id.compareTo(a.id));
    return all;
  }
}

class FileStore {
  static final List<FileItem> userFiles = [];

  static void addFile(FileItem item) {
    userFiles.insert(0, item);
  }

  static void deleteFile(String id) {
    userFiles.removeWhere((f) => f.id == id);
  }
}

class FilesFoldersScreen extends StatefulWidget {
  const FilesFoldersScreen({super.key});

  @override
  State<FilesFoldersScreen> createState() => _FilesFoldersScreenState();
}

class _FilesFoldersScreenState extends State<FilesFoldersScreen> {
  int _tab = 0;
  final _tabs = const ['Recent', 'Pictures', 'Videos', 'Documents', 'Downloads', 'Music'];
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isScanning = false;
  List<FileItem> _scannedFiles = [];

  @override
  void initState() {
    super.initState();
    _requestPermissionAndScan();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _requestPermissionAndScan() async {
    if (Platform.isAndroid) {
      try {
        if (await Permission.manageExternalStorage.isGranted == false) {
          await Permission.manageExternalStorage.request();
        }
        if (await Permission.storage.isGranted == false) {
          await Permission.storage.request();
        }
        if (await Permission.photos.isGranted == false) {
          await Permission.photos.request();
        }
        if (await Permission.videos.isGranted == false) {
          await Permission.videos.request();
        }
        if (await Permission.audio.isGranted == false) {
          await Permission.audio.request();
        }
      } catch (_) {}
    }
    await _scanStorage();
  }

  Future<void> _scanStorage() async {
    setState(() => _isScanning = true);
    try {
      final scanned = await LocalFileScanner.scanAllCategories();
      if (mounted) {
        setState(() {
          _scannedFiles = scanned;
          _isScanning = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isScanning = false);
      }
    }
  }

  Future<void> _pickFileFromSystem() async {
    try {
      FileType fileType = FileType.any;
      if (_tab == 1) fileType = FileType.image;
      if (_tab == 2) fileType = FileType.video;
      if (_tab == 5) fileType = FileType.audio;

      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: fileType,
      );

      if (result != null && result.files.isNotEmpty) {
        for (final pf in result.files) {
          if (pf.path != null) {
            final fileName = pf.name;
            final cat = _tabs[_tab == 0 ? 3 : _tab];

            IconData icon = Icons.insert_drive_file_rounded;
            Color color = AppColors.primaryBlue;

            if (cat == 'Pictures') {
              icon = Icons.image_rounded;
              color = const Color(0xFF22C55E);
            } else if (cat == 'Videos') {
              icon = Icons.videocam_rounded;
              color = const Color(0xFFEF4444);
            } else if (cat == 'Documents') {
              icon = Icons.description_rounded;
              color = const Color(0xFF3B82F6);
            } else if (cat == 'Music') {
              icon = Icons.audiotrack_rounded;
              color = const Color(0xFF8B5CF6);
            } else {
              icon = Icons.download_rounded;
              color = const Color(0xFFF59E0B);
            }

            final sizeKb = (pf.size / 1024).round();
            final sizeStr = sizeKb > 1024 ? '${(sizeKb / 1024).toStringAsFixed(1)} MB' : '$sizeKb KB';

            final newItem = FileItem(
              id: pf.path!,
              name: fileName,
              category: cat,
              meta: '$sizeStr · Just imported',
              icon: icon,
              color: color,
              isDeviceFile: true,
              path: pf.path,
            );

            setState(() {
              FileStore.addFile(newItem);
            });
          }
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.white,
              content: Text('${result.files.length} file(s) imported from device!', style: const TextStyle(color: Colors.black)),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.redAccent,
            content: Text('File picker error: ${e.toString()}', style: const TextStyle(color: Colors.white)),
          ),
        );
      }
    }
  }

  List<FileItem> get _filteredFiles {
    List<FileItem> list = [...FileStore.userFiles, ..._scannedFiles];
    if (_tab > 0) {
      final selectedCategory = _tabs[_tab];
      list = list.where((f) => f.category == selectedCategory).toList();
    }

    if (_searchQuery.isNotEmpty) {
      list = list.where((f) => f.name.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
    }
    return list;
  }

  void _deleteFile(FileItem file) {
    setState(() {
      if (file.isDeviceFile) {
        _scannedFiles.removeWhere((f) => f.id == file.id);
      } else {
        FileStore.deleteFile(file.id);
      }
    });
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Colors.white,
        duration: Duration(seconds: 3),
        content: Text('Item removed from view', style: TextStyle(color: Colors.black)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final files = _filteredFiles;

    return Scaffold(
      appBar: SubScreenTopBar(
        title: 'Files & Folders',
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, size: 20, color: AppColors.primaryBlue),
            tooltip: 'Scan Device Storage',
            onPressed: _requestPermissionAndScan,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primaryBlue,
        onPressed: _pickFileFromSystem,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Browse Device', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: WallpaperBackground(
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              // Search Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.white, fontSize: 13.5),
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Search files...',
                      hintStyle: TextStyle(color: AppColors.textSecondary),
                      prefixIcon: Icon(Icons.search, size: 20, color: AppColors.textSecondary),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Categories Tabs (Recent, Pictures, Videos, Documents, Downloads, Music)
              SizedBox(
                height: 34,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: _tabs.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final selected = i == _tab;
                    return GestureDetector(
                      onTap: () => setState(() => _tab = i),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected ? AppColors.primaryBlue : AppColors.card,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: selected ? AppColors.primaryBlue : AppColors.divider,
                          ),
                        ),
                        child: Text(
                          _tabs[i],
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                            color: selected ? Colors.white : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),

              // Files List
              Expanded(
                child: _isScanning
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(color: AppColors.primaryBlue),
                            SizedBox(height: 12),
                            Text('Scanning Internal Storage...',
                                style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                          ],
                        ),
                      )
                    : files.isEmpty
                        ? Center(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.folder_open_rounded, size: 48, color: AppColors.textSecondary),
                                  const SizedBox(height: 12),
                                  Text(
                                    'No ${_tabs[_tab]} files found',
                                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Tap "Browse Device" below to pick any picture, video, document, or audio file from your internal storage!',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primaryBlue,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                    onPressed: _pickFileFromSystem,
                                    icon: const Icon(Icons.folder_outlined, color: Colors.white, size: 18),
                                    label: const Text('Browse Internal Storage', style: TextStyle(color: Colors.white)),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                            itemCount: files.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (context, i) {
                              final f = files[i];
                              return Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.card,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: AppColors.divider),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: f.color.withValues(alpha: 0.18),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(f.icon, color: f.color, size: 18),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            f.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.white),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${f.category} · ${f.meta}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
                                          ),
                                        ],
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () => _deleteFile(f),
                                      child: const Padding(
                                        padding: EdgeInsets.all(4),
                                        child: Icon(Icons.delete_outline_rounded, size: 18, color: Color(0xFFEF4444)),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
