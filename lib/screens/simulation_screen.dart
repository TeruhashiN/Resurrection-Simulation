import 'dart:math';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../models/app_settings.dart';
import '../models/life_choice.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_strings.dart';
import '../widgets/character_avatar.dart';
import '../widgets/dream_background.dart';
import '../widgets/menu_button.dart';
import 'life_gameplay_screen.dart';

/// BitLife-style Fate Roll screen where the player rolls their random next life
/// origin (weighted by rarity) along with a connected unique trait & stats.
class SimulationScreen extends StatefulWidget {
  const SimulationScreen({
    super.key,
    required this.settings,
  });

  final AppSettings settings;

  @override
  State<SimulationScreen> createState() => _SimulationScreenState();
}

class _SimulationScreenState extends State<SimulationScreen> {
  static const Set<String> _unlockedOriginIds = {'royalty', 'poor'};

  final Random _random = Random();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _surnameController = TextEditingController();

  RolledDestiny? _rolledDestiny;
  CharacterGender _selectedGender = CharacterGender.boy;
  bool _confirmed = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _surnameController.dispose();
    super.dispose();
  }

  void _selectGender(CharacterGender gender) {
    if (_selectedGender == gender && _rolledDestiny == null) return;
    if (widget.settings.hapticsEnabled) {
      HapticFeedback.selectionClick();
    }
    SoundService.instance.playButton(
      ButtonSoundType.click,
      enabled: widget.settings.soundEnabled,
    );
    setState(() {
      _selectedGender = gender;
      if (_rolledDestiny != null) {
        final RolledDestiny updated = createDestinyForOrigin(
          _rolledDestiny!.origin,
          _random,
          preferredGender: gender,
        );
        _rolledDestiny = updated;
        _firstNameController.text = updated.firstName;
        _surnameController.text = updated.surname;
      }
    });
  }

  void _selectOrigin(LifeOrigin origin) {
    if (!_unlockedOriginIds.contains(origin.id)) return;
    if (widget.settings.hapticsEnabled) {
      HapticFeedback.mediumImpact();
    }
    SoundService.instance.playButton(
      ButtonSoundType.primary,
      enabled: widget.settings.soundEnabled,
    );
    final RolledDestiny result = createDestinyForOrigin(
      origin,
      _random,
      preferredGender: _selectedGender,
    );
    setState(() {
      _rolledDestiny = result;
      _confirmed = false;
      _firstNameController.text = result.firstName;
      _surnameController.text = result.surname;
    });
  }

  void _rerollGenes() {
    if (_rolledDestiny == null) return;
    if (widget.settings.hapticsEnabled) {
      HapticFeedback.selectionClick();
    }
    SoundService.instance.playButton(
      ButtonSoundType.click,
      enabled: widget.settings.soundEnabled,
    );
    final String keepFirst = _firstNameController.text.trim().isEmpty
        ? _rolledDestiny!.firstName
        : _firstNameController.text.trim();
    final String keepSurname = _surnameController.text.trim().isEmpty
        ? _rolledDestiny!.surname
        : _surnameController.text.trim();
    final RolledDestiny fresh = createDestinyForOrigin(
      _rolledDestiny!.origin,
      _random,
      preferredGender: _selectedGender,
    ).copyWithName(firstName: keepFirst, surname: keepSurname);
    setState(() => _rolledDestiny = fresh);
  }

  void _confirmRebirth() {
    if (_rolledDestiny == null) return;
    final String firstName = _firstNameController.text.trim().isEmpty
        ? _rolledDestiny!.firstName
        : _firstNameController.text.trim();
    final String surname = _surnameController.text.trim().isEmpty
        ? _rolledDestiny!.surname
        : _surnameController.text.trim();

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => LifeGameplayScreen(
          settings: widget.settings,
          destiny: _rolledDestiny!.copyWithName(
            firstName: firstName,
            surname: surname,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppStrings s = AppStrings(widget.settings.language);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          _confirmed
              ? s.appSubtitle
              : AppStrings.t('Choose Your Character'),
          style: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.8),
        ),
      ),
      body: DreamBackground(
        animateParticles: widget.settings.ambientParticlesEnabled,
        child: SafeArea(
          child: _confirmed && _rolledDestiny != null
              ? _buildRebirthSummary(context, _rolledDestiny!)
              : _buildFateRollerView(context),
        ),
      ),
    );
  }

  Widget _buildFateRollerView(BuildContext context) {
    final List<LifeOrigin> availableOrigins = kLifeOrigins
        .where((o) => _unlockedOriginIds.contains(o.id))
        .toList();
    final List<LifeOrigin> lockedOrigins = kLifeOrigins
        .where((o) => !_unlockedOriginIds.contains(o.id))
        .toList();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                children: [
                  _buildAvailableRolesCard(availableOrigins),
                  if (_rolledDestiny != null) ...[
                    const SizedBox(height: 16),
                    _buildRolledDestinyCard(_rolledDestiny!),
                  ],
                  const SizedBox(height: 16),
                  _buildLockedRolesCard(lockedOrigins),
                ],
              ),
            ),
            // Sticky bottom action bar
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: BoxDecoration(
                color: AppTheme.deepNight.withValues(alpha: 0.88),
                border: Border(
                  top: BorderSide(
                    color: AppTheme.accentLavender.withValues(alpha: 0.25),
                  ),
                ),
              ),
              child: _rolledDestiny == null
                  ? Text(
                      AppStrings.t(
                        'Select Royalty or Poor above to begin your next life.',
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.mutedText,
                      ),
                    )
                  : MenuButton(
                      key: const Key('begin_life_button'),
                      label: AppStrings(widget.settings.language)
                          .beginAnotherLife,
                      icon: Icons.auto_awesome_rounded,
                      variant: MenuButtonVariant.primary,
                      hapticsEnabled: widget.settings.hapticsEnabled,
                      soundEnabled: widget.settings.soundEnabled,
                      onPressed: _confirmRebirth,
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvailableRolesCard(List<LifeOrigin> availableOrigins) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: AppTheme.midnightIndigo.withValues(alpha: 0.78),
        border: Border.all(
          color: AppTheme.accentCyan.withValues(alpha: 0.35),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.t('CHOOSE GENDER'),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppTheme.accentLavender,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final CharacterGender g in CharacterGender.values) ...[
                Expanded(
                  child: Material(
                    color: _selectedGender == g
                        ? g.color.withValues(alpha: 0.18)
                        : AppTheme.deepNight.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      key: Key('select_gender_${g.name}'),
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => _selectGender(g),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 12,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: _selectedGender == g
                                ? g.color
                                : Colors.white12,
                            width: _selectedGender == g ? 1.8 : 1.0,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              g.icon,
                              color: _selectedGender == g
                                  ? g.color
                                  : AppTheme.mutedText,
                              size: 20,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              AppStrings.t(g.label),
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: _selectedGender == g
                                    ? AppTheme.softWhite
                                    : AppTheme.mutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (g == CharacterGender.boy) const SizedBox(width: 10),
              ],
            ],
          ),
          const SizedBox(height: 14),
          Text(
            AppStrings.t('AVAILABLE ROLES'),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppTheme.accentCyan,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          ...availableOrigins.map((origin) {
            final bool selected = _rolledDestiny?.origin.id == origin.id;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: selected
                    ? origin.accentColor.withValues(alpha: 0.16)
                    : AppTheme.deepNight.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  key: Key('select_origin_${origin.id}'),
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _selectOrigin(origin),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selected
                            ? origin.accentColor
                            : origin.accentColor.withValues(alpha: 0.35),
                        width: selected ? 1.8 : 1.1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: origin.accentColor.withValues(alpha: 0.18),
                            border: Border.all(color: origin.accentColor),
                          ),
                          child: Icon(
                            origin.icon,
                            color: origin.accentColor,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${AppStrings.t(origin.name)} • ${AppStrings.t(origin.subtitle)}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.softWhite,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                AppStrings.t(
                                  'Power: ${origin.signaturePower.name}',
                                ),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: origin.accentColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          selected
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          color: selected
                              ? origin.accentColor
                              : AppTheme.mutedText,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildLockedRolesCard(List<LifeOrigin> lockedOrigins) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: AppTheme.midnightIndigo.withValues(alpha: 0.55),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.t('LOCKED ROLES (COMING SOON)'),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppTheme.mutedText,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          ...lockedOrigins.map((origin) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: AppTheme.deepNight.withValues(alpha: 0.38),
                  border: Border.all(color: Colors.white12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.lock_rounded,
                      color: AppTheme.mutedText.withValues(alpha: 0.7),
                      size: 18,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${AppStrings.t(origin.name)} • ${AppStrings.t(origin.rarity.label)}',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.mutedText.withValues(alpha: 0.75),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.white10,
                      ),
                      child: Text(
                        AppStrings.t('LOCKED'),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.mutedText,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildRolledDestinyCard(RolledDestiny destiny) {
    final LifeOrigin origin = destiny.origin;
    final UniqueTrait trait = destiny.trait;
    final Color rarityColor = origin.rarity.color;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: AppTheme.midnightIndigo.withValues(alpha: 0.84),
        border: Border.all(
          color: rarityColor.withValues(alpha: 0.7),
          width: 1.6,
        ),
        boxShadow: [
          BoxShadow(
            color: rarityColor.withValues(alpha: 0.2),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: origin.accentColor.withValues(alpha: 0.16),
                  border: Border.all(
                    color: origin.accentColor.withValues(alpha: 0.65),
                    width: 1.4,
                  ),
                ),
                child: Icon(
                  origin.icon,
                  size: 30,
                  color: origin.accentColor,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            AppStrings.t(origin.name),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.softWhite,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _RarityPill(rarity: origin.rarity),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppStrings.t(origin.subtitle),
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: origin.accentColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Rolled Gender + Editable First Name & Surname
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: AppTheme.deepNight.withValues(alpha: 0.65),
              border: Border.all(
                color: destiny.gender.color.withValues(alpha: 0.45),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CharacterAvatar(
                      gender: destiny.gender,
                      age: 18,
                      size: 38,
                      hasCrown: destiny.origin.id == 'royalty',
                      seed: destiny.fullName.hashCode,
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'NEW IDENTITY',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.mutedText,
                        letterSpacing: 1.3,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: destiny.gender.color.withValues(alpha: 0.16),
                        border: Border.all(
                          color: destiny.gender.color.withValues(alpha: 0.55),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            destiny.gender.icon,
                            size: 14,
                            color: destiny.gender.color,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            destiny.gender.label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: destiny.gender.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('first_name_field'),
                        controller: _firstNameController,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppTheme.softWhite,
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: InputDecoration(
                          labelText: 'First Name',
                          labelStyle: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.mutedText,
                          ),
                          isDense: true,
                          filled: true,
                          fillColor:
                              AppTheme.midnightIndigo.withValues(alpha: 0.7),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: AppTheme.accentLavender
                                  .withValues(alpha: 0.35),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        key: const Key('surname_field'),
                        controller: _surnameController,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppTheme.softWhite,
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Surname',
                          labelStyle: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.mutedText,
                          ),
                          isDense: true,
                          filled: true,
                          fillColor:
                              AppTheme.midnightIndigo.withValues(alpha: 0.7),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: AppTheme.accentLavender
                                  .withValues(alpha: 0.35),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            origin.description,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.mutedText,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          // Signature Power box
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: origin.accentColor.withValues(alpha: 0.1),
              border: Border.all(
                color: origin.accentColor.withValues(alpha: 0.55),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  origin.signaturePower.icon,
                  color: origin.accentColor,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'SIGNATURE POWER',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.mutedText,
                          letterSpacing: 1.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        origin.signaturePower.name,
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: origin.accentColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        origin.signaturePower.description,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppTheme.mutedText,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Connected Unique Trait box
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: AppTheme.deepNight.withValues(alpha: 0.65),
              border: Border.all(
                color: trait.rarity.color.withValues(alpha: 0.55),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(trait.icon, color: trait.rarity.color, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CONNECTED UNIQUE TRAIT',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.mutedText,
                          letterSpacing: 1.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              trait.name,
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.softWhite,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _RarityPill(rarity: trait.rarity),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        trait.description,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppTheme.mutedText,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        trait.bonusSummary,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: trait.rarity.color,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Text(
                  AppStrings.t('STARTING LIFE STATS'),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.accentCyan,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: _rerollGenes,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: AppTheme.accentCyan.withValues(alpha: 0.14),
                    border: Border.all(
                      color: AppTheme.accentCyan.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.casino_rounded,
                        size: 13,
                        color: AppTheme.accentCyan,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        AppStrings.t('Reroll Genes'),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.accentCyan,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _StatBar(
            label: 'Health',
            value: destiny.finalStats.health,
            color: const Color(0xFF5CF2C7),
          ),
          _StatBar(
            label: 'Intelligence',
            value: destiny.finalStats.intelligence,
            color: AppTheme.accentCyan,
          ),
          _StatBar(
            label: 'Wealth',
            value: destiny.finalStats.wealth,
            color: const Color(0xFFFFD166),
          ),
          _StatBar(
            label: 'Skills',
            value: destiny.finalStats.skills,
            color: AppTheme.accentLavender,
          ),
          _StatBar(
            label: 'Powers (Mana)',
            value: destiny.finalStats.powers,
            color: const Color(0xFFFF6EC7),
          ),
          if (destiny.momGenes != null && destiny.dadGenes != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: AppTheme.deepNight.withValues(alpha: 0.62),
                border: Border.all(
                  color: AppTheme.accentLavender.withValues(alpha: 0.4),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.biotech_rounded,
                        size: 15,
                        color: AppTheme.accentLavender,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          AppStrings.t("PARENTS' GENES (MOM & DAD)"),
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.accentLavender,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _ParentGeneRow(
                    roleLabel: AppStrings.t('Mom'),
                    genes: destiny.momGenes!,
                    roleColor: const Color(0xFFFF85C0),
                  ),
                  const SizedBox(height: 6),
                  _ParentGeneRow(
                    roleLabel: AppStrings.t('Dad'),
                    genes: destiny.dadGenes!,
                    roleColor: AppTheme.accentCyan,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRebirthSummary(BuildContext context, RolledDestiny destiny) {
    final LifeOrigin origin = destiny.origin;
    final UniqueTrait trait = destiny.trait;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              color: AppTheme.midnightIndigo.withValues(alpha: 0.85),
              border: Border.all(
                color: origin.rarity.color.withValues(alpha: 0.65),
                width: 1.5,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(origin.icon, size: 48, color: origin.accentColor),
                const SizedBox(height: 12),
                const Text(
                  'YEAR 0 • NEW LIFE BEGINS',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.accentCyan,
                    letterSpacing: 2.0,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      origin.name,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.softWhite,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _RarityPill(rarity: origin.rarity),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Power: ${origin.signaturePower.name}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: origin.accentColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Blessed with ${trait.name} (${trait.rarity.label})',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: trait.rarity.color,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  origin.description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.mutedText,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 22),
                MenuButton(
                  label: 'Return to Menu',
                  icon: Icons.arrow_back_rounded,
                  variant: MenuButtonVariant.secondary,
                  hapticsEnabled: widget.settings.hapticsEnabled,
                  soundEnabled: widget.settings.soundEnabled,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatBar extends StatelessWidget {
  const _StatBar({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 92,
            child: Text(
              AppStrings.t(label),
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppTheme.softWhite,
              ),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: value / 100,
                minHeight: 8,
                backgroundColor: AppTheme.deepNight.withValues(alpha: 0.75),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 30,
            child: Text(
              '$value',
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RarityPill extends StatelessWidget {
  const _RarityPill({required this.rarity});

  final ChoiceRarity rarity;

  @override
  Widget build(BuildContext context) {
    final Color color = rarity.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: color.withValues(alpha: 0.16),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Text(
        AppStrings.t(rarity.label),
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          color: color,
          letterSpacing: 0.9,
        ),
      ),
    );
  }
}

class _ParentGeneRow extends StatelessWidget {
  const _ParentGeneRow({
    required this.roleLabel,
    required this.genes,
    required this.roleColor,
  });

  final String roleLabel;
  final ParentGenes genes;
  final Color roleColor;

  Widget _geneChip(String label, int val, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        color: color.withValues(alpha: 0.14),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        '$label $val',
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$roleLabel: ${genes.name}',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: roleColor,
          ),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 5,
          runSpacing: 4,
          children: [
            _geneChip('HP', genes.health, const Color(0xFF5CF2C7)),
            _geneChip('INT', genes.intelligence, AppTheme.accentCyan),
            _geneChip('WLT', genes.wealth, const Color(0xFFFFD166)),
            _geneChip('SKL', genes.skills, AppTheme.accentLavender),
            _geneChip('MP', genes.powers, const Color(0xFFFF6EC7)),
          ],
        ),
      ],
    );
  }
}
