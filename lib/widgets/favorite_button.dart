import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/favorites_storage.dart';

class FavoriteButton extends StatefulWidget {
  const FavoriteButton({super.key, required this.meal, this.storage});

  final Meal meal;
  final FavoritesStorage? storage;

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  late final FavoritesStorage _storage = widget.storage ?? FavoritesStorage();
  late Future<bool> _favorite;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _favorite = _readStatus();
  }

  Future<bool> _readStatus() async => _storage.isFavorite(widget.meal.id);

  void _retry() {
    final status = _readStatus()..ignore();
    setState(() {
      _favorite = status;
    });
  }

  Future<void> _toggle(bool isFavorite) async {
    setState(() {
      _saving = true;
    });

    var updated = isFavorite;
    try {
      await _storage.setFavorite(widget.meal, !isFavorite);
      updated = !isFavorite;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not update favorites. Try again.'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _favorite = Future.value(updated);
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _favorite,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return IconButton(
            tooltip: 'Retry loading favorite',
            onPressed: _retry,
            icon: const Icon(Icons.refresh),
          );
        }
        final isFavorite = snapshot.data ?? false;
        return IconButton(
          tooltip: isFavorite ? 'Remove from favorites' : 'Save to favorites',
          onPressed:
              snapshot.connectionState == ConnectionState.done && !_saving
              ? () => _toggle(isFavorite)
              : null,
          icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
        );
      },
    );
  }
}
