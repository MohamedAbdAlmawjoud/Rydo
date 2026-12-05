import 'package:material_ui/material_ui.dart';

import 'package:rydo/core/models/place.dart';
import 'package:rydo/user/map/cubit/map_state.dart';

class SearchResultsList extends StatelessWidget {
  const SearchResultsList({
    super.key,
    required this.status,
    required this.results,
    required this.onSelected,
  });

  final SearchStatus status;
  final List<Place> results;
  final ValueChanged<Place> onSelected;

  @override
  Widget build(BuildContext context) {
    if (status == SearchStatus.idle) return const SizedBox.shrink();

    return Card(
      elevation: 6,
      margin: const EdgeInsets.only(top: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 260),
        child: _body(),
      ),
    );
  }

  Widget _body() {
    switch (status) {
      case SearchStatus.searching:
        return const Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 12),
              Text('Searching...'),
            ],
          ),
        );

      case SearchStatus.failed:
        return const Padding(
          padding: EdgeInsets.all(16),
          child: Text('Search failed. Check your connection and try again.'),
        );

      case SearchStatus.done:
        if (results.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Text('No places found'),
          );
        }
        return ListView.separated(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          itemCount: results.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (_, i) {
            final place = results[i];
            return ListTile(
              leading: const Icon(Icons.place_outlined),
              title: Text(
                place.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () => onSelected(place),
            );
          },
        );

      case SearchStatus.idle:
        return const SizedBox.shrink();
    }
  }
}
