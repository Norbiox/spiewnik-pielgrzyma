import 'package:flutter/material.dart';

class GroupHeaderWidget extends StatelessWidget {
  final String title;
  final int hymnCount;
  final bool isCollapsed;
  final VoidCallback onTap;

  const GroupHeaderWidget({
    super.key,
    required this.title,
    required this.hymnCount,
    required this.isCollapsed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 48.0,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.centerLeft,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '$title ($hymnCount)',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
              Icon(
                isCollapsed ? Icons.expand_more : Icons.expand_less,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SubgroupHeaderWidget extends StatelessWidget {
  final String title;
  final int hymnCount;
  final bool isCollapsed;
  final VoidCallback onTap;

  const SubgroupHeaderWidget({
    super.key,
    required this.title,
    required this.hymnCount,
    required this.isCollapsed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 40.0,
          padding: const EdgeInsets.only(left: 24, right: 16),
          alignment: Alignment.centerLeft,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '$title ($hymnCount)',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              Icon(
                isCollapsed ? Icons.expand_more : Icons.expand_less,
                size: 20,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
