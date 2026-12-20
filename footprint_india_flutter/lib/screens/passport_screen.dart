import 'package:flutter/material.dart';

import '../client.dart';

const heritageRegions = [
  'Andhra Pradesh',
  'Arunachal Pradesh',
  'Assam',
  'Bihar',
  'Chhattisgarh',
  'Goa',
  'Gujarat',
  'Haryana',
  'Himachal Pradesh',
  'Jharkhand',
  'Karnataka',
  'Kerala',
  'Madhya Pradesh',
  'Maharashtra',
  'Manipur',
  'Meghalaya',
  'Mizoram',
  'Nagaland',
  'Odisha',
  'Punjab',
  'Rajasthan',
  'Sikkim',
  'Tamil Nadu',
  'Telangana',
  'Tripura',
  'Uttar Pradesh',
  'Uttarakhand',
  'West Bengal',
  'Andaman and Nicobar Islands',
  'Chandigarh',
  'Dadra and Nagar Haveli and Daman and Diu',
  'Delhi',
  'Jammu and Kashmir',
  'Ladakh',
  'Lakshadweep',
  'Puducherry',
];

class PassportScreen extends StatefulWidget {
  const PassportScreen({super.key, required this.ownerId});
  final String ownerId;

  @override
  State<PassportScreen> createState() => _PassportScreenState();
}

class _PassportScreenState extends State<PassportScreen> {
  late Future<List<String>> _explored = client.place.getExploredStates(
    widget.ownerId,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('India Heritage Passport')),
      body: FutureBuilder<List<String>>(
        future: _explored,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Could not load your heritage passport.'),
                  TextButton(
                    onPressed: () => setState(
                      () => _explored = client.place.getExploredStates(
                        widget.ownerId,
                      ),
                    ),
                    child: const Text('Try again'),
                  ),
                ],
              ),
            );
          }

          final visited = snapshot.data?.toSet() ?? <String>{};
          final normalizedVisited = visited.map(_normalize).toSet();
          final count = heritageRegions.where((region) {
            final normalizedRegion = _normalize(region);
            return normalizedVisited.any(
              (value) =>
                  value == normalizedRegion ||
                  value.endsWith(', $normalizedRegion'),
            );
          }).length;
          final percent = count / heritageRegions.length;
          return RefreshIndicator(
            onRefresh: () async => setState(
              () => _explored = client.place.getExploredStates(widget.ownerId),
            ),
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your journey across India',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$count of ${heritageRegions.length} states and union territories explored',
                        ),
                        const SizedBox(height: 14),
                        LinearProgressIndicator(value: percent, minHeight: 8),
                        const SizedBox(height: 10),
                        Text(
                          count == 0
                              ? 'Explore a place to stamp your first region.'
                              : '$count ${count == 1 ? 'region' : 'regions'} in your travel story.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'STATES & UNION TERRITORIES',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth > 800
                        ? 4
                        : constraints.maxWidth > 560
                        ? 3
                        : 2;
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: heritageRegions.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        childAspectRatio: 2.8,
                      ),
                      itemBuilder: (context, index) {
                        final region = heritageRegions[index];
                        final isVisited = normalizedVisited.contains(
                          _normalize(region),
                        );
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: isVisited
                                ? Theme.of(
                                    context,
                                  ).colorScheme.primary.withValues(alpha: .13)
                                : Theme.of(context).colorScheme.surface,
                            border: Border.all(
                              color: isVisited
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context).dividerColor,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isVisited
                                    ? Icons.verified
                                    : Icons.circle_outlined,
                                size: 17,
                                color: isVisited
                                    ? Theme.of(context).colorScheme.primary
                                    : Theme.of(context).disabledColor,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  region,
                                  maxLines: 2,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _normalize(String value) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
}
