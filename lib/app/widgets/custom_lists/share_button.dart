import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:share_plus/share_plus.dart';
import 'package:spiewnik_pielgrzyma/app/providers/custom_lists/provider.dart';
import 'package:spiewnik_pielgrzyma/models/custom_list.dart';

/// Uploads the list if it is still private, then opens the system share sheet.
class ShareListButton extends StatefulWidget {
  final CustomList list;

  const ShareListButton({super.key, required this.list});

  @override
  State<ShareListButton> createState() => _ShareListButtonState();
}

class _ShareListButtonState extends State<ShareListButton> {
  bool _uploading = false;

  static const String _shareBase =
      'https://spiewnikpielgrzyma.norbertchmiel.pl/dolacz.html';

  Future<void> _share() async {
    final list = widget.list;
    final provider = GetIt.I<CustomListProvider>();
    final messenger = ScaffoldMessenger.of(context);
    if (!list.isShared) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          content: const Text(
              'Gdy zaczniesz udostępniać listę innym, każdy posiadacz linku '
              'będzie mógł ją edytować. Kontynuować?'),
          actions: [
            FilledButton.tonal(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Nie'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Tak'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    setState(() => _uploading = true);
    try {
      final shared = await provider.shareList(list);
      // Do not open the sheet over another screen.
      if (!mounted) return;
      setState(() => _uploading = false);
      await SharePlus.instance.share(ShareParams(
        text: '$_shareBase?t=${shared.shareToken}',
      ));
    } catch (e) {
      debugPrint('shareList failed: $e');
      if (mounted) setState(() => _uploading = false);
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Nie udało się udostępnić listy. Sprawdź połączenie.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_uploading) {
      return const Padding(
        padding: EdgeInsets.all(12.0),
        child: SizedBox.square(
          dimension: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    return IconButton(
      icon: const Icon(Icons.share),
      tooltip: 'Udostępnij listę',
      onPressed: _share,
    );
  }
}
