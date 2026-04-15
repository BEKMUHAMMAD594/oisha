import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

const int kFreeTopicsCount = 5;
const String kPremiumProductId = 'premium_full_access';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PremiumController.instance.initialize();
  runApp(const OishaApp());
}

class OishaApp extends StatelessWidget {
  const OishaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseTheme = ThemeData.light();
    final textTheme = GoogleFonts.plusJakartaSansTextTheme(baseTheme.textTheme)
        .copyWith(
          displayLarge: GoogleFonts.playfairDisplay(
            fontSize: 42,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
          displayMedium: GoogleFonts.playfairDisplay(
            fontSize: 34,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
          titleLarge: GoogleFonts.playfairDisplay(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
          titleMedium: GoogleFonts.playfairDisplay(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
        );

    return MaterialApp(
      title: 'Oisha R.A.H',
      debugShowCheckedModeBanner: false,
      theme: baseTheme.copyWith(
        useMaterial3: true,
        textTheme: textTheme,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.teal,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: AppColors.mist,
      ),
      home: const HomeScreen(),
    );
  }
}

class AppColors {
  static const Color ink = Color(0xFF0C1B2A);
  static const Color mist = Color(0xFFF4F1EC);
  static const Color sand = Color(0xFFF8E8D8);
  static const Color teal = Color(0xFF0F6C6D);
  static const Color coral = Color(0xFFEE7A5B);
  static const Color gold = Color(0xFFE2B24C);
  static const Color slate = Color(0xFF4C5C68);
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final books = BookCatalog.books;

    return Scaffold(
      body: Stack(
        children: [
          const _Backdrop(),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              children: [
                _staggered(start: 0.0, child: const _HeroCard()),
                const SizedBox(height: 18),
                _staggered(
                  start: 0.1,
                  child: _PremiumStrip(onTap: () => PremiumSheet.show(context)),
                ),
                const SizedBox(height: 26),
                _staggered(
                  start: 0.2,
                  child: Text(
                    'Kitoblar',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: 12),
                for (int i = 0; i < books.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _staggered(
                      start: 0.25 + (i * 0.1),
                      child: BookCard(
                        book: books[i],
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => BookDetailScreen(book: books[i]),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _staggered({required double start, required Widget child}) {
    final animation = CurvedAnimation(
      parent: _controller,
      curve: Interval(start, 1.0, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.08),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }
}

class _Backdrop extends StatelessWidget {
  const _Backdrop();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFF8EFE3), Color(0xFFE7F0EE)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: const [
          Positioned(
            top: -80,
            right: -40,
            child: _GlowCircle(color: AppColors.gold, size: 220),
          ),
          Positioned(
            bottom: -120,
            left: -60,
            child: _GlowCircle(color: AppColors.coral, size: 260),
          ),
          Positioned(
            top: 160,
            left: -40,
            child: _GlowCircle(color: AppColors.teal, size: 160),
          ),
        ],
      ),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  const _GlowCircle({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withOpacity(0.2),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.25),
            blurRadius: 80,
            spreadRadius: 10,
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F6C6D), Color(0xFF123B4A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 24,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Oisha R.A.H',
            style: Theme.of(
              context,
            ).textTheme.displayMedium?.copyWith(color: Colors.white),
          ),
          Text(
            'Hadicha R.A.H',
            style: Theme.of(
              context,
            ).textTheme.displayMedium?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 10),
          Text(
            'Ikki kitob, umrlik hikmat. Bepul boshlang, keyin to\'liq tajribani oching.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.white.withOpacity(0.85),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const [
              _Chip(label: '5 mavzu bepul'),
              _Chip(label: 'Premium kirish'),
              _Chip(label: '2 ta kitob'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.24)),
      ),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.labelLarge?.copyWith(color: Colors.white),
      ),
    );
  }
}

class _PremiumStrip extends StatelessWidget {
  const _PremiumStrip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.85),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.white),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 14,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.sand,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.star_rounded, color: AppColors.coral),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Premium juda ajoyib - barcha mavzular va ikkinchi kitobni ochadi.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.ink,
                  height: 1.3,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward, color: AppColors.ink),
          ],
        ),
      ),
    );
  }
}

class BookCard extends StatelessWidget {
  const BookCard({required this.book, required this.onTap, super.key});

  final Book book;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: PremiumController.instance,
      builder: (context, _) {
        final hasPremiumAccess = PremiumController.instance.premiumUnlocked;
        final accessLabel = hasPremiumAccess
            ? 'Barchasi ochiq'
            : (book.premiumOnly ? 'Faqat Premium' : '5 mavzu bepul');

        return InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Ink(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 18,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                _BookBadge(isPremium: book.premiumOnly && !hasPremiumAccess),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        book.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        book.subtitle,
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(color: AppColors.slate),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        book.description,
                        style: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.copyWith(height: 1.35),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        children: [
                          _Tag(
                            text: accessLabel,
                            color: hasPremiumAccess
                                ? AppColors.teal
                                : (book.premiumOnly
                                      ? AppColors.coral
                                      : AppColors.teal),
                          ),
                          if (!book.premiumOnly && !hasPremiumAccess)
                            _Tag(text: '5+ Premium', color: AppColors.gold),
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.slate),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BookBadge extends StatelessWidget {
  const _BookBadge({required this.isPremium});

  final bool isPremium;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 66,
      width: 66,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: isPremium ? AppColors.coral : AppColors.teal,
      ),
      child: Icon(
        isPremium ? Icons.lock_rounded : Icons.menu_book_rounded,
        color: Colors.white,
        size: 32,
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: color),
      ),
    );
  }
}

class BookDetailScreen extends StatelessWidget {
  const BookDetailScreen({required this.book, super.key});

  final Book book;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const _Backdrop(),
          CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                backgroundColor: Colors.transparent,
                elevation: 0,
                expandedHeight: 200,
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsetsDirectional.only(
                    start: 20,
                    bottom: 16,
                  ),
                  title: Text(
                    book.subtitle,
                    style: Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(color: Colors.white),
                  ),
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF0F6C6D), Color(0xFF123B4A)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            book.title,
                            style: Theme.of(context).textTheme.displaySmall
                                ?.copyWith(color: Colors.white),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            book.description,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: PremiumCallout(
                    isPremiumOnly: book.premiumOnly,
                    onTap: () => PremiumSheet.show(context),
                  ),
                ),
              ),
              if (book.source == BookSource.db)
                SliverToBoxAdapter(
                  child: FutureBuilder<List<Topic>>(
                    future: DbService.fetchTopics(book.dbAssetPath ?? ''),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Padding(
                          padding: EdgeInsets.all(20),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      final topics = snapshot.data ?? [];
                      return _TopicList(topics: topics, book: book);
                    },
                  ),
                )
              else
                SliverToBoxAdapter(
                  child: _TopicList(topics: book.topics, book: book),
                ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
            ],
          ),
        ],
      ),
    );
  }
}

class PremiumCallout extends StatelessWidget {
  const PremiumCallout({
    required this.isPremiumOnly,
    required this.onTap,
    super.key,
  });

  final bool isPremiumOnly;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: PremiumController.instance,
      builder: (context, _) {
        final hasPremiumAccess = PremiumController.instance.premiumUnlocked;
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.sand,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  hasPremiumAccess ? Icons.verified : Icons.lock_rounded,
                  color: hasPremiumAccess ? AppColors.teal : AppColors.coral,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  hasPremiumAccess
                      ? 'Premium faol. Barcha boblar ochiq.'
                      : isPremiumOnly
                      ? 'Bu kitob to\'liq premium. Juda ajoyib - barcha boblarni ochish uchun sotib oling.'
                      : 'Dastlabki 5 mavzu bepul. Qolgani premium va albatta arziydi.',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(height: 1.35),
                ),
              ),
              TextButton(
                onPressed: hasPremiumAccess ? null : onTap,
                child: Text(hasPremiumAccess ? 'Ochildi' : 'Ochish'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TopicList extends StatelessWidget {
  const _TopicList({required this.topics, required this.book});

  final List<Topic> topics;
  final Book book;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: PremiumController.instance,
      builder: (context, _) {
        final hasPremiumAccess = PremiumController.instance.premiumUnlocked;
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) {
            final topic = topics[index];
            final isLocked = book.isTopicLocked(
              index,
              hasPremiumAccess: hasPremiumAccess,
            );

            return InkWell(
              onTap: () {
                if (isLocked) {
                  PremiumSheet.show(context);
                  return;
                }
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TopicDetailScreen(topic: topic),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(18),
              child: Ink(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 12,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      height: 44,
                      width: 44,
                      decoration: BoxDecoration(
                        color: isLocked
                            ? AppColors.coral.withOpacity(0.2)
                            : AppColors.teal.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        isLocked ? Icons.lock_rounded : Icons.menu_book_rounded,
                        color: isLocked ? AppColors.coral : AppColors.teal,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            topic.title,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            topic.preview,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AppColors.slate),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _Tag(
                      text: isLocked ? 'Premium' : 'Bepul',
                      color: isLocked ? AppColors.coral : AppColors.teal,
                    ),
                  ],
                ),
              ),
            );
          },
          separatorBuilder: (context, index) => const SizedBox(height: 14),
          itemCount: topics.length,
        );
      },
    );
  }
}

class TopicDetailScreen extends StatelessWidget {
  const TopicDetailScreen({required this.topic, super.key});

  final Topic topic;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const _Backdrop(),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                ),
                const SizedBox(height: 12),
                Text(
                  topic.title,
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white),
                  ),
                  child: Text(
                    topic.text,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(height: 1.5),
                  ),
                ),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: () => PremiumSheet.show(context),
                  icon: const Icon(Icons.star_rounded),
                  label: const Text('Premiumni ochish'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PremiumSheet {
  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => const _PremiumSheetBody(),
    );
  }
}

class _PremiumSheetBody extends StatefulWidget {
  const _PremiumSheetBody();

  @override
  State<_PremiumSheetBody> createState() => _PremiumSheetBodyState();
}

class _PremiumSheetBodyState extends State<_PremiumSheetBody> {
  late final PremiumController _premiumController;

  @override
  void initState() {
    super.initState();
    _premiumController = PremiumController.instance;
    _premiumController.addListener(_onPremiumStateChanged);
  }

  @override
  void dispose() {
    _premiumController.removeListener(_onPremiumStateChanged);
    super.dispose();
  }

  void _onPremiumStateChanged() {
    final message = _premiumController.statusMessage;
    if (!mounted || message == null) {
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
    _premiumController.clearStatusMessage();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _premiumController,
      builder: (context, _) {
        final isLoading = _premiumController.isLoading;
        final hasPremiumAccess = _premiumController.premiumUnlocked;
        final product = _premiumController.premiumProduct;

        return Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    height: 4,
                    width: 40,
                    decoration: BoxDecoration(
                      color: AppColors.sand,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  hasPremiumAccess ? 'Premium faol' : 'Premiumga o\'tish',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  hasPremiumAccess
                      ? 'Sizda premium ochilgan. Endi barcha boblar ochiq.'
                      : 'Premium juda ajoyib xarid - 1-kitobdagi 6-14 mavzularni va ikkinchi kitobni to\'liq ochadi.',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(height: 1.4),
                ),
                const SizedBox(height: 8),
                Text(
                  'Premium ID: $kPremiumProductId',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: AppColors.slate),
                ),
                if (product != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Narx: ${product.price}',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: AppColors.slate),
                  ),
                ],
                const SizedBox(height: 16),
                _BenefitRow(text: '1-kitobdagi 14 mavzuga to\'liq kirish'),
                _BenefitRow(text: '2-kitobdagi barcha maxsus boblar'),
                _BenefitRow(text: 'Offline o\'qish, istalgan vaqtda'),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: hasPremiumAccess || isLoading
                        ? null
                        : () => _premiumController.buyPremium(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.teal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            hasPremiumAccess ? 'Sotib olindi' : 'Premium olish',
                          ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: isLoading
                        ? null
                        : () => _premiumController.restorePurchases(),
                    child: const Text('Xaridni tiklash'),
                  ),
                ),
                const SizedBox(height: 6),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Yopish'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BenefitRow extends StatelessWidget {
  const _BenefitRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: AppColors.teal, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

class PremiumController extends ChangeNotifier {
  PremiumController._();

  static final PremiumController instance = PremiumController._();
  static const String _premiumPrefsKey = 'premium_unlocked';

  final InAppPurchase _inAppPurchase = InAppPurchase.instance;

  StreamSubscription<List<PurchaseDetails>>? _purchaseSubscription;
  ProductDetails? _premiumProduct;
  bool _storeAvailable = false;
  bool _premiumUnlocked = false;
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _statusMessage;

  bool get storeAvailable => _storeAvailable;
  bool get premiumUnlocked => _premiumUnlocked;
  bool get isLoading => _isLoading;
  ProductDetails? get premiumProduct => _premiumProduct;
  String? get statusMessage => _statusMessage;

  Future<void> initialize() async {
    if (_isInitialized) {
      return;
    }
    _isInitialized = true;

    final prefs = await SharedPreferences.getInstance();
    _premiumUnlocked = prefs.getBool(_premiumPrefsKey) ?? false;

    _purchaseSubscription = _inAppPurchase.purchaseStream.listen(
      _handlePurchaseUpdates,
      onError: (_) {
        _isLoading = false;
        _statusMessage = 'Xarid xizmatida xatolik yuz berdi.';
        notifyListeners();
      },
    );

    _storeAvailable = await _inAppPurchase.isAvailable();
    if (_storeAvailable) {
      await _loadPremiumProduct();
    } else {
      _statusMessage = 'In-app purchase hozircha mavjud emas.';
    }
    notifyListeners();
  }

  Future<void> _loadPremiumProduct() async {
    final response = await _inAppPurchase.queryProductDetails({
      kPremiumProductId,
    });

    if (response.error != null) {
      _statusMessage = 'Mahsulot ma\'lumotini olishda xatolik.';
      return;
    }

    if (response.productDetails.isEmpty) {
      _statusMessage = 'Mahsulot topilmadi: $kPremiumProductId';
      return;
    }

    _premiumProduct = response.productDetails.first;
  }

  Future<void> buyPremium() async {
    if (_premiumUnlocked) {
      _statusMessage = 'Premium allaqachon faol.';
      notifyListeners();
      return;
    }

    if (!_storeAvailable) {
      _statusMessage = 'In-app purchase bu qurilmada mavjud emas.';
      notifyListeners();
      return;
    }

    if (_premiumProduct == null) {
      await _loadPremiumProduct();
      if (_premiumProduct == null) {
        notifyListeners();
        return;
      }
    }

    _isLoading = true;
    _statusMessage = null;
    notifyListeners();

    final didStartPurchase = await _inAppPurchase.buyNonConsumable(
      purchaseParam: PurchaseParam(productDetails: _premiumProduct!),
    );

    if (!didStartPurchase) {
      _isLoading = false;
      _statusMessage = 'Xaridni boshlab bo\'lmadi.';
      notifyListeners();
    }
  }

  Future<void> restorePurchases() async {
    if (!_storeAvailable) {
      _statusMessage = 'In-app purchase bu qurilmada mavjud emas.';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _statusMessage = null;
    notifyListeners();

    await _inAppPurchase.restorePurchases();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _handlePurchaseUpdates(
    List<PurchaseDetails> purchaseDetailsList,
  ) async {
    for (final purchase in purchaseDetailsList) {
      if (purchase.productID != kPremiumProductId) {
        if (purchase.pendingCompletePurchase) {
          await _inAppPurchase.completePurchase(purchase);
        }
        continue;
      }

      switch (purchase.status) {
        case PurchaseStatus.pending:
          _isLoading = true;
          _statusMessage = 'Xarid jarayoni davom etmoqda...';
          break;
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          _premiumUnlocked = true;
          _isLoading = false;
          _statusMessage = 'Premium muvaffaqiyatli ochildi.';
          await _persistPremiumState(true);
          break;
        case PurchaseStatus.error:
          _isLoading = false;
          _statusMessage = 'Xaridda xatolik. Qayta urinib ko\'ring.';
          break;
        case PurchaseStatus.canceled:
          _isLoading = false;
          _statusMessage = 'Xarid bekor qilindi.';
          break;
      }

      if (purchase.pendingCompletePurchase) {
        await _inAppPurchase.completePurchase(purchase);
      }
    }

    notifyListeners();
  }

  Future<void> _persistPremiumState(bool unlocked) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_premiumPrefsKey, unlocked);
  }

  void clearStatusMessage() {
    _statusMessage = null;
    notifyListeners();
  }

  Future<void> shutdown() async {
    await _purchaseSubscription?.cancel();
  }
}

class BookCatalog {
  static final List<Book> books = [
    Book(
      id: 'book-1',
      title: 'Oisha roziyallohu anho',
      subtitle: '1-kitob',
      description: 'Asosiy boblar, asl matn asosida.',
      premiumOnly: false,
      source: BookSource.db,
      dbAssetPath: 'assets/oyisha.db',
      topics: const [],
    ),
    Book(
      id: 'book-2',
      title: 'Hadicha roziyallohu anho',
      subtitle: '2-kitob (Premium)',
      description: 'Ikkinchi kitobning faqat premium boblari.',
      premiumOnly: true,
      source: BookSource.db,
      dbAssetPath: 'assets/hadicha_.db',
      topics: const [],
    ),
  ];
}

enum BookSource { db, static }

class Book {
  const Book({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.premiumOnly,
    required this.source,
    required this.topics,
    this.dbAssetPath,
  });

  final String id;
  final String title;
  final String subtitle;
  final String description;
  final bool premiumOnly;
  final BookSource source;
  final List<Topic> topics;
  final String? dbAssetPath;

  bool isTopicLocked(int index, {required bool hasPremiumAccess}) {
    if (hasPremiumAccess) {
      return false;
    }
    if (premiumOnly) {
      return true;
    }
    return index >= kFreeTopicsCount;
  }
}

class Topic {
  const Topic({required this.id, required this.title, required this.text});

  final int id;
  final String title;
  final String text;

  String get preview {
    final trimmed = text.replaceAll('\n', ' ').trim();
    if (trimmed.length <= 120) {
      return trimmed;
    }
    return '${trimmed.substring(0, 120)}...';
  }

  factory Topic.fromRow(Map<String, Object?> row) {
    return Topic(
      id: row['_id'] as int,
      title: (row['title'] as String).trim(),
      text: (row['text'] as String).trim(),
    );
  }
}

class DbService {
  static final Map<String, Database> _dbs = {};

  static Future<Database> _open(String assetPath) async {
    if (_dbs.containsKey(assetPath)) {
      return _dbs[assetPath]!;
    }
    final dir = await getApplicationDocumentsDirectory();
    final filename = p.basename(assetPath);
    final path = p.join(dir.path, filename);
    final exists = await databaseExists(path);

    if (!exists) {
      final data = await rootBundle.load(assetPath);
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      await File(path).writeAsBytes(bytes, flush: true);
    }

    final db = await openDatabase(path, readOnly: true);
    _dbs[assetPath] = db;
    return db;
  }

  static Future<List<Topic>> fetchTopics(String assetPath) async {
    if (assetPath.isEmpty) {
      return [];
    }
    final db = await _open(assetPath);
    final rows = await db.query('tab', orderBy: '_id ASC');
    return rows.map(Topic.fromRow).toList();
  }
}
