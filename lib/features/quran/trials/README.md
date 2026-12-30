# chrome صفحة المصحف — `trial/quran-chrome`

فرع تجربة. ملف واحد جديد بس، ومفيش أي ملف قائم اتعدّل.
الصفحة نفسها **صورة المصحف المطبوعة** زي ما هي — الـchrome ده حوالين الصورة، مش جزء منها.

## اللي في الملف

| ويدجت | إيه ده |
| --- | --- |
| `QuranTopToolbar` | الشريط العلوي التفاعلي اللي بيظهر عند اللمس: القائمة، الوضع والخلفيات، التجويد، الفواصل |
| `QuranPlayerBar` | شريط المشغّل السفلي: شريط تقدّم، تشغيل/إيقاف، اسم القارئ، السورة والآية، التكرار، البحث |

الاتنين **عرض بحت (stateless)**: بياخدوا الحالة والكولباكات من برّه، ومابيعملوش أي منطق.
مفيش فيهم أي رسم نص قرآن ولا زخرفة صفحة، فمابيتأثروش بأي قرار على شكل الصفحة.

## الاستخدام

```dart
Stack(
  children: [
    MushafPageImage(page: 350),          // الصفحة زي ما هي
    if (chromeVisible)
      Positioned(
        top: 0, left: 0, right: 0,
        child: QuranTopToolbar(
          tajweedOn: tajweed,
          onMenu: openMenu,
          onTheme: openTones,
          onTajweed: toggleTajweed,
          onSeparators: openSeparators,
        ),
      ),
    if (chromeVisible)
      Positioned(
        bottom: 0, left: 0, right: 0,
        child: QuranPlayerBar(
          reciter: reciter.name,
          surahName: 'سورة النور',
          ayah: 3,
          playing: audio.isPlaying,
          progress: audio.pageProgress,
          onPlayPause: audio.toggle,
          onRepeat: audio.cycleRepeat,
          onSearch: openSearch,
        ),
      ),
  ],
)
```

## الهوية

- الزمردي: `QuranChromePalette.emerald` = `0xFF0E3B3A` — نفس `MushafOrnament.teal` في التطبيق.
- الذهبي: `Brand.gold` / `Brand.goldBright` من `lib/core/brand.dart`.
- الخطوط: `Cairo` للواجهة، والأرقام من `arabicNumber` في `lib/core/arabic_digits.dart`.

## حالة الكود

مكتوب ومستقل، بس **ماتبناش ولا اتحللش محليًا** (مفيش Android toolchain في بيئة الشغل)،
والـCI بيشتغل على `main` بس فالفرع ده مش بيتحقق منه تلقائيًا.
