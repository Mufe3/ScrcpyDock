part of '../main.dart';

extension _TabAboutExt on _DashboardPanelState {
  // TAB 5: TENTANG / ABOUT (CLEAN MINIMALIST DESIGN - ESCRCPY STYLE)
  Widget _buildTabAbout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 24),

        // App Icon (Displayed as-is without cropping)
        Center(
          child: Image.asset(
            'assets/icon.png',
            height: 72,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => const Icon(
              Icons.phone_android_rounded,
              size: 40,
              color: Color(0xFF238636),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Title & Version
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'ScrcpyDock',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: t.textPrimary,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
              decoration: BoxDecoration(
                color: t.bgButton,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: t.borderSubtle),
              ),
              child: Text(
                'v1.0.0',
                style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w600, color: t.textSecondary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Italic Description (Directly inspired by escrcpy)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Display and control your Android device graphically with scrcpy, powered by Flutter.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              fontStyle: FontStyle.italic,
              color: t.textSecondary,
              height: 1.45,
            ),
          ),
        ),
        const SizedBox(height: 22),

        // Action Buttons Row (escrcpy-style)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OutlinedButton.icon(
              onPressed: _openRecordingsFolder,
              icon: const Icon(Icons.video_library_outlined, size: 13),
              label: Text(tr('Recordings', 'Rekaman'), style: const TextStyle(fontSize: 10)),
              style: OutlinedButton.styleFrom(
                foregroundColor: t.textPrimary,
                side: BorderSide(color: t.borderSecondary),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: _openScreenshotFolder,
              icon: const Icon(Icons.photo_camera_outlined, size: 13),
              label: Text(tr('Screenshots', 'Foto'), style: const TextStyle(fontSize: 10)),
              style: OutlinedButton.styleFrom(
                foregroundColor: t.textPrimary,
                side: BorderSide(color: t.borderSecondary),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: _showDonateDialog,
              icon: const Icon(Icons.favorite_rounded, size: 13),
              label: Text(tr('Donate', 'Donasi'), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE5534B),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                elevation: 0,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Secondary Link (Folder Makro)
        Center(
          child: TextButton.icon(
            onPressed: () => _openFolderInFileManager(_macroDirectory.path),
            icon: Icon(Icons.bookmark_border_rounded, size: 12, color: t.textSecondary),
            label: Text(
              tr('Open Macro Folder', 'Buka Folder Makro'),
              style: TextStyle(fontSize: 9, color: t.textSecondary),
            ),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: TextButton.icon(
            onPressed: () => _showEngineMissingDialog(),
            icon: Icon(Icons.terminal_rounded, size: 12, color: t.textSecondary),
            label: Text(
              tr('Scrcpy & ADB Engine Setup', 'Panduan Engine Scrcpy & ADB'),
              style: TextStyle(fontSize: 9, color: t.textSecondary),
            ),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ),
        const SizedBox(height: 36),

        // Subtle Minimal Footer
        Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          alignment: Alignment.center,
          child: Text(
            'Scrcpy & Android ADB • Powered by Flutter',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 9, color: t.textMuted),
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

}
