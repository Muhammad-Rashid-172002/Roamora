import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../experiences/presentation/experience_details_screen.dart';
import '../../home/data/models/home_experience.dart';
import '../../social/presentation/public_profile_screen.dart';
import '../data/explore_repository.dart';
import '../data/models/explore_person.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final ExploreRepository _repository = ExploreRepository();
  String _filter = 'Experiences';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 5),
              child: Text(
                'Explore',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.6,
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Discover experiences and verified people across Roamora.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13.5,
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 42,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                children: ['Experiences', 'Locals', 'Travelers'].map((value) {
                  final selected = _filter == value;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(value),
                      selected: selected,
                      showCheckmark: false,
                      selectedColor: AppColors.softOrange,
                      side: BorderSide(
                        color:
                            selected ? AppColors.primary : AppColors.border,
                      ),
                      onSelected: (_) => setState(() => _filter = value),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(child: _buildContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_filter == 'Experiences') {
      return StreamBuilder<List<HomeExperience>>(
        stream: _repository.watchExperiences(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const _Loading();
          }

          final items = snapshot.data ?? const <HomeExperience>[];
          if (items.isEmpty) {
            return const _Empty('No published experiences yet.');
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 5, 20, 120),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = items[index];
              return _ExperienceListTile(
                experience: item,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ExperienceDetailsScreen(
                        experienceId: item.id,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      );
    }

    final role = _filter == 'Locals' ? 'local' : 'traveler';

    return StreamBuilder<List<ExplorePerson>>(
      stream: _repository.watchPeople(role),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _Loading();
        }

        final people = snapshot.data ?? const <ExplorePerson>[];
        if (people.isEmpty) {
          return _Empty('No verified ${role}s to show right now.');
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 5, 20, 120),
          itemCount: people.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final person = people[index];
            return Material(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(19),
              child: InkWell(
                borderRadius: BorderRadius.circular(19),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          PublicProfileScreen(userId: person.uid),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(19),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 27,
                        backgroundColor: AppColors.softOrange,
                        backgroundImage: person.photoUrl == null
                            ? null
                            : NetworkImage(person.photoUrl!),
                        child: person.photoUrl == null
                            ? const Icon(
                                Icons.person_rounded,
                                color: AppColors.primary,
                              )
                            : null,
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    person.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                if (person.verified) ...[
                                  const SizedBox(width: 5),
                                  const Icon(
                                    Icons.verified_rounded,
                                    color: AppColors.verified,
                                    size: 17,
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              [person.city, person.country]
                                  .where((e) => e.isNotEmpty)
                                  .join(', '),
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _ExperienceListTile extends StatelessWidget {
  const _ExperienceListTile({
    required this.experience,
    required this.onTap,
  });

  final HomeExperience experience;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: SizedBox(
                  width: 88,
                  height: 88,
                  child: experience.imageUrl == null
                      ? Container(
                          color: AppColors.softOrange,
                          child: const Icon(
                            Icons.travel_explore_rounded,
                            color: AppColors.primary,
                          ),
                        )
                      : Image.network(
                          experience.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              Container(color: AppColors.imagePlaceholder),
                        ),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      experience.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${experience.city} · ${experience.rating.toStringAsFixed(1)} ★',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${experience.currency} ${experience.price} / person',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();
  @override
  Widget build(BuildContext context) => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
}

class _Empty extends StatelessWidget {
  const _Empty(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
}
