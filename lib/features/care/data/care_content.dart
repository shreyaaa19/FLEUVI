import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/care_guide.dart';

/// Evidence-based, plain-language educational content for the FLEUVI Care Hub.
/// Does not diagnose medical conditions or promise that foods cure symptoms.
class CareContent {
  CareContent._();

  // ── 1. PERIOD HYGIENE GUIDE ────────────────────────────────────────────────
  static const List<CareArticle> periodHygieneArticles = [
    CareArticle(
      id: 'pad_usage',
      title: 'Proper sanitary pad usage',
      summary: 'Simple habits for comfortable, secure everyday protection.',
      icon: Icons.layers_outlined,
      bgColor: AppColors.blushSoft,
      accentColor: AppColors.blushRose,
      bullets: [
        'Choose an absorbency and length that fits your flow (lighter liners/pads for spotting, regular for average days, longer or overnight pads for heavy days).',
        'Peel off the adhesive backing cleanly and press the pad flat onto cotton underwear so it stays comfortable without bunching.',
        'If using wings, wrap them smoothly underneath to keep edges secure and reduce side leaks.',
        'Keep spare pads in a clean, dry pouch inside your bag or pocket so they stay hygienic.',
      ],
    ),
    CareArticle(
      id: 'pad_changing_frequency',
      title: 'How often to check and change pads',
      summary: 'Staying fresh helps prevent odor, dampness, and skin irritation.',
      icon: Icons.schedule_rounded,
      bgColor: AppColors.lavenderSoft,
      accentColor: AppColors.lavenderDeep,
      bullets: [
        'Check your pad every 3–5 hours during the day depending on your flow.',
        'Change sooner whenever a pad feels wet, saturated, heavy, or uncomfortable — even if a reminder timer has not gone off yet.',
        'On lighter days, still change regularly so moisture and bacteria do not build up.',
      ],
      safetyTip:
          'Avoid wearing one disposable pad all day simply because flow is light.',
    ),
    CareArticle(
      id: 'handwashing',
      title: 'Handwashing before and after changing',
      summary: 'One of the easiest ways to reduce infection risk.',
      icon: Icons.clean_hands_outlined,
      bgColor: AppColors.skySoft,
      accentColor: AppColors.skyAccent,
      bullets: [
        'Wash hands with clean running water and soap before handling a fresh pad or period product.',
        'Wash hands again right after removing, wrapping, and disposing of a used product.',
        'When traveling without soap and water, clean with an alcohol-based hand sanitizer or clean wipe until you can wash properly.',
      ],
    ),
    CareArticle(
      id: 'safe_disposal',
      title: 'Safe disposal of used pads',
      summary: 'Keeping washrooms clean and protecting plumbing.',
      icon: Icons.delete_outline_rounded,
      bgColor: AppColors.cream,
      accentColor: AppColors.peachAccent,
      bullets: [
        'Roll or fold the used pad inward, then wrap it securely in the wrapper of the new pad or in toilet/scrap paper.',
        'Place the wrapped pad in a covered dustbin or designated sanitary disposal bin.',
        'Never flush sanitary pads, pantyliners, or tampons down the toilet — they can block pipes and harm waterways.',
      ],
    ),
    CareArticle(
      id: 'prevent_irritation',
      title: 'Preventing irritation and discomfort',
      summary: 'Gentle care for sensitive skin during your period.',
      icon: Icons.spa_outlined,
      bgColor: AppColors.sageSoft,
      accentColor: AppColors.sageAccent,
      bullets: [
        'Wash the outer genital area gently with plain warm water (mild, unscented soap only on the outside if desired). The vagina cleans itself naturally.',
        'Avoid scented pads, douches, sprays, or harsh wipes, which can irritate sensitive skin and disturb natural balance.',
        'Pat dry gently with a clean towel and wear breathable cotton underwear whenever possible.',
        'If redness, itching, or rash keeps happening, consider switching to unscented or cotton-top pads — and check with a doctor if it persists.',
      ],
    ),
    CareArticle(
      id: 'travel_and_sleep',
      title: 'Menstrual hygiene during travel and sleep',
      summary: 'Practical tips for feeling calm overnight or on the move.',
      icon: Icons.luggage_outlined,
      bgColor: AppColors.peachSoft,
      accentColor: AppColors.peachAccent,
      bullets: [
        'For sleep: put on a fresh, longer or overnight pad right before bed, change it right after waking, and consider a dark towel or period underwear for extra peace of mind.',
        'For travel: pack extra products, spare underwear, a small pack of plain tissues, hand sanitizer, and a sealable disposal pouch.',
        'Plan quick restroom breaks every few hours during long trips so you can check comfortably.',
      ],
    ),
  ];

  // ── 2. MENSTRUAL PRODUCT SAFETY (5 SEPARATE GUIDES) ────────────────────────
  static const List<ProductSafetyGuide> productSafetyGuides = [
    ProductSafetyGuide(
      id: 'sanitary_pads',
      name: 'Sanitary pads',
      tagline: 'External, beginner-friendly disposable protection',
      icon: Icons.layers_outlined,
      bgColor: AppColors.blushSoft,
      accentColor: AppColors.blushRose,
      changeWindow: 'Check every 3–5 hours (sooner if wet or full)',
      usageSteps: [
        'Wash hands before opening a clean pad.',
        'Match pad absorbency to your flow level.',
        'Secure the pad smoothly inside clean cotton underwear.',
        'Put on a fresh pad before sleep and change when waking up.',
      ],
      cleaningAndDisposal: [
        'Wrap used pads tightly in paper or the new pad wrapper.',
        'Throw into a covered trash bin — never flush.',
        'Wash hands with soap and water afterward.',
      ],
      safetyNotes: [
        'Choose unscented pads if your skin feels sensitive.',
        'Change immediately if damp, saturated, or causing chafing.',
        'See a healthcare professional for persistent rashes, itching, or unusual odor.',
      ],
    ),
    ProductSafetyGuide(
      id: 'tampons',
      name: 'Tampons',
      tagline: 'Internal absorbent protection — timing & absorbency matter',
      icon: Icons.health_and_safety_outlined,
      bgColor: AppColors.lavenderSoft,
      accentColor: AppColors.lavenderDeep,
      changeWindow: 'Change every 4–8 hours • Never leave in longer than 8 hours',
      usageSteps: [
        'Wash hands thoroughly with soap and water before and after use.',
        'Use the lowest absorbency that manages your flow.',
        'Insert gently following the instructions inside your tampon pack, making sure the string stays outside.',
        'Remember to remove the last tampon at the end of your period.',
      ],
      cleaningAndDisposal: [
        'Wrap used tampons in toilet paper and place them in a bin — do not flush.',
        'Alternate with pads overnight if you plan to sleep longer than 8 hours.',
      ],
      safetyNotes: [
        'Leaving a tampon in too long or using higher absorbency than needed increases the risk of Toxic Shock Syndrome (TSS), a rare but serious illness.',
        'Seek urgent medical care if you develop sudden high fever, vomiting, diarrhea, dizziness, fainting, muscle aches, or a sunburn-like rash while using a tampon.',
      ],
    ),
    ProductSafetyGuide(
      id: 'menstrual_cups',
      name: 'Menstrual cups',
      tagline: 'Reusable internal silicone/TPE cup',
      icon: Icons.local_drink_outlined,
      bgColor: AppColors.skySoft,
      accentColor: AppColors.skyAccent,
      changeWindow: 'Empty every 8–12 hours (follow brand instructions)',
      usageSteps: [
        'Wash hands cleanly with soap and water before insertion and removal.',
        'Fold the cup as shown in its guide and check gently that it sits comfortably and has opened.',
        'Always break the seal softly by pinching the base before pulling it out.',
      ],
      cleaningAndDisposal: [
        'During your period: empty into the toilet, rinse thoroughly with clean drinking-quality water, and wash with mild unscented soap only if recommended by the brand.',
        'Between cycles: boil/sterilize the cup as directed by the manufacturer and let it air-dry fully before storing in a breathable cotton pouch (never an airtight plastic bag).',
      ],
      safetyNotes: [
        'If your cup causes pain, irritation, or has visible damage/cracks, stop using it and replace it.',
        'Check with a healthcare provider if you use an IUD or have severe discomfort inserting/removing a cup.',
        'Seek urgent medical care for sudden high fever, rash, dizziness, or feeling very unwell.',
      ],
    ),
    ProductSafetyGuide(
      id: 'period_underwear',
      name: 'Period underwear',
      tagline: 'Reusable absorbent underwear',
      icon: Icons.checkroom_outlined,
      bgColor: AppColors.sageSoft,
      accentColor: AppColors.sageAccent,
      changeWindow: 'Change within 8–12 hours (sooner if damp or full)',
      usageSteps: [
        'Pick the absorbency rating designed for your flow (light, moderate, heavy, or overnight).',
        'Can be worn alone or as backup protection alongside a cup, tampon, or pad.',
        'Change into a fresh pair whenever the inner layer starts to feel wet or uncomfortable.',
      ],
      cleaningAndDisposal: [
        'Rinse in cool running water right after removing until the water runs mostly clear.',
        'Machine-wash cold/gentle with mild detergent — avoid bleach and fabric softeners (they reduce absorbency).',
        'Air-dry thoroughly before wearing or storing (avoid high-heat tumble drying unless the brand allows it).',
      ],
      safetyNotes: [
        'Storing damp underwear in sealed bags for long periods can cause odors or mildew.',
        'Follow the manufacturer garment care label to keep layers hygienic and effective.',
      ],
    ),
    ProductSafetyGuide(
      id: 'reusable_cloth_pads',
      name: 'Reusable cloth pads',
      tagline: 'Washable fabric pads for gentle, low-waste comfort',
      icon: Icons.eco_outlined,
      bgColor: AppColors.cream,
      accentColor: AppColors.peachAccent,
      changeWindow: 'Change every 4–6 hours (sooner if wet or saturated)',
      usageSteps: [
        'Wash hands before and after changing.',
        'Snap the wings securely around snug cotton underwear with the absorbent side facing up.',
        'Keep spare clean pads and a separate breathable/wet bag with you when out.',
      ],
      cleaningAndDisposal: [
        'Rinse used pads in cool water soon after changing (hot water can set stains).',
        'Wash thoroughly with mild detergent in a washing machine or by hand — skip fabric softener so absorbency stays strong.',
        'Dry completely in bright sunlight or a clean, airy place before storing.',
      ],
      safetyNotes: [
        'Never wear a cloth pad that is still slightly damp — make sure it dries fully inside and out.',
        'Inspect fabrics regularly and retire pads that develop lingering odor, damage, or stiff buildup.',
      ],
    ),
  ];

  // ── 3. PERIOD DO'S AND DON'TS + MYTHS ──────────────────────────────────────
  static const List<DoDontTopic> doAndDontTopics = [
    DoDontTopic(
      id: 'hygiene',
      title: 'Menstrual hygiene',
      icon: Icons.clean_hands_outlined,
      bgColor: AppColors.blushSoft,
      accentColor: AppColors.blushRose,
      dos: [
        'Change pads or products regularly and wash hands before and after.',
        'Rinse the outer area gently with plain warm water.',
        'Wear clean, breathable cotton underwear.',
      ],
      donts: [
        'Do not douche or use perfumed vaginal washes/sprays.',
        'Do not flush disposable pads or tampons down the toilet.',
        'Do not ignore dampness, rashes, or strong unusual odors.',
      ],
    ),
    DoDontTopic(
      id: 'exercise',
      title: 'Exercise & physical activity',
      icon: Icons.directions_walk_rounded,
      bgColor: AppColors.sageSoft,
      accentColor: AppColors.sageAccent,
      dos: [
        'Try light or moderate movement like walking, gentle yoga, or stretching if you feel up to it.',
        'Adjust intensity based on your energy and comfort.',
        'Drink water before and after moving.',
      ],
      donts: [
        'Do not force intense workouts if you feel dizzy, faint, or exhausted.',
        'Do not feel guilty for choosing rest on heavy or painful days.',
      ],
    ),
    DoDontTopic(
      id: 'bathing',
      title: 'Bathing',
      icon: Icons.shower_outlined,
      bgColor: AppColors.skySoft,
      accentColor: AppColors.skyAccent,
      dos: [
        'Shower or take a warm bath whenever you like — warm water can help you feel fresh and relaxed.',
        'Use a clean towel and pat dry gently.',
      ],
      donts: [
        'Do not skip bathing out of myth — staying clean helps prevent irritation.',
        'Do not use very hot water or strongly scented bath products on sensitive skin.',
      ],
    ),
    DoDontTopic(
      id: 'sleep',
      title: 'Sleep & rest',
      icon: Icons.bedtime_outlined,
      bgColor: AppColors.lavenderSoft,
      accentColor: AppColors.lavenderDeep,
      dos: [
        'Aim for steady, restful sleep and short quiet breaks if tired.',
        'Use a fresh overnight pad, cup, or period underwear before bed.',
        'Keep your room cool and comfortable.',
      ],
      donts: [
        'Do not sleep with a tampon longer than 8 hours.',
        'Do not fall asleep on an active electric heating pad.',
      ],
    ),
    DoDontTopic(
      id: 'food_habits',
      title: 'Food habits',
      icon: Icons.restaurant_outlined,
      bgColor: AppColors.cream,
      accentColor: AppColors.peachAccent,
      dos: [
        'Eat regular balanced meals so your energy stays steadier.',
        'Sip water and warm drinks throughout the day.',
        'Include iron-rich foods, fruits, and vegetables when comfortable.',
      ],
      donts: [
        'Do not skip meals expecting cramps to vanish.',
        'Do not overdo very salty foods or heavy caffeine if they worsen bloating or jitters for you.',
      ],
    ),
    DoDontTopic(
      id: 'discomfort',
      title: 'Managing period discomfort',
      icon: Icons.self_improvement_rounded,
      bgColor: AppColors.peachSoft,
      accentColor: AppColors.peachAccent,
      dos: [
        'Try a wrapped warm compress, gentle stretches, or calm breathing.',
        'Track pain levels so you can spot patterns and share clear notes with a doctor if needed.',
        'Follow pharmacist or doctor guidance before taking any pain medicine.',
      ],
      donts: [
        'Do not place boiling-hot water bottles directly on bare skin.',
        'Do not brush off severe, worsening pain that stops daily activities.',
      ],
    ),
  ];

  static const List<MythFactItem> commonMyths = [
    MythFactItem(
      myth: 'You should not bathe or wash your hair during your period.',
      fact:
          'Bathing and washing your hair are completely safe during a period. Warm showers often help you feel fresher and more relaxed.',
    ),
    MythFactItem(
      myth: 'You must avoid all exercise while menstruating.',
      fact:
          'Gentle to moderate movement like walking or stretching is safe for most people and may even help ease mild discomfort and boost mood.',
    ),
    MythFactItem(
      myth: 'Extreme period pain is always normal and you just have to endure it.',
      fact:
          'Mild cramps can be common, but severe pain that interrupts school, work, or sleep is worth discussing with a healthcare professional.',
    ),
    MythFactItem(
      myth: 'Period blood is dirty or impure.',
      fact:
          'Period blood is a completely natural mixture of blood and uterine lining — menstruation is a normal biological process, never dirty.',
    ),
    MythFactItem(
      myth: 'Cold drinks or sour foods stop or harm your period.',
      fact:
          'There is no medical evidence that cold water, ice cream, or sour foods harm your uterus or stop menstruation. Eat what feels gentle and comfortable for your stomach.',
    ),
    MythFactItem(
      myth: 'Cycle apps can guarantee your exact period or fertile day.',
      fact:
          'Even regular cycles can shift due to stress, sleep, illness, or travel. Tracking dates are always estimates, never guarantees or contraception.',
    ),
  ];

  // ── 4. FOOD AND HYDRATION ──────────────────────────────────────────────────
  static const List<CareArticle> foodAndHydrationArticles = [
    CareArticle(
      id: 'iron_rich',
      title: 'Iron-rich foods',
      summary: 'Helpful nutrients to support your body during bleeding days.',
      icon: Icons.eco_outlined,
      bgColor: AppColors.blushSoft,
      accentColor: AppColors.blushRose,
      bullets: [
        'Plant sources: lentils (dal), chickpeas, kidney beans, spinach, leafy greens, tofu, pumpkin seeds, and fortified cereals.',
        'Animal sources: eggs, lean poultry, fish, and lean meats.',
        'Tip: pairing plant-based iron with vitamin C foods (like oranges, lemon juice, bell peppers, or tomatoes) helps your body absorb iron more easily.',
      ],
      safetyTip:
          'Only start iron supplements if a doctor recommends them after checking your needs.',
    ),
    CareArticle(
      id: 'fruits_veggies',
      title: 'Fruits and vegetables',
      summary: 'Color, gentle fiber, and natural hydration in every meal.',
      icon: Icons.apple_outlined,
      bgColor: AppColors.sageSoft,
      accentColor: AppColors.sageAccent,
      bullets: [
        'Fresh fruits like bananas, berries, oranges, melon, and papaya offer vitamins, minerals, and hydration.',
        'Vegetables like broccoli, leafy greens, carrots, cucumber, and sweet potatoes support balanced digestion.',
        'Easy option when tired: a simple fruit bowl, vegetable soup, or smoothie.',
      ],
    ),
    CareArticle(
      id: 'balanced_meals',
      title: 'Balanced meals',
      summary: 'Steady nourishment without strict food rules.',
      icon: Icons.restaurant_outlined,
      bgColor: AppColors.cream,
      accentColor: AppColors.peachAccent,
      bullets: [
        'Try combining complex carbs (oats, brown rice, whole-wheat roti), protein (dal, eggs, yogurt, tofu, fish), and healthy fats (nuts, seeds, olive oil).',
        'Smaller, regular meals may feel gentler if you experience nausea or bloating.',
        'Enjoy comforting cravings in moderation — there is no need for guilt.',
      ],
    ),
    CareArticle(
      id: 'hydration',
      title: 'Hydration',
      summary: 'Gentle fluids to stay refreshed through your cycle.',
      icon: Icons.water_drop_outlined,
      bgColor: AppColors.skySoft,
      accentColor: AppColors.skyAccent,
      bullets: [
        'Sip plain water steadily across the day instead of waiting until you feel very thirsty.',
        'Warm drinks like ginger tea, peppermint tea, chamomile tea, or light broth can feel soothing.',
        'Water-rich foods such as cucumber, oranges, soup, and watermelon also count toward hydration.',
      ],
    ),
    CareArticle(
      id: 'discomfort_foods',
      title: 'Foods that may help manage discomfort',
      summary: 'Options some people find comforting alongside other self-care.',
      icon: Icons.local_cafe_outlined,
      bgColor: AppColors.lavenderSoft,
      accentColor: AppColors.lavenderDeep,
      bullets: [
        'Ginger (warm ginger tea or cooked food) may help ease mild nausea or cramp discomfort for some people.',
        'Magnesium-containing foods like nuts, seeds, whole grains, beans, and dark chocolate in moderation are part of a balanced diet.',
        'Omega-3 sources such as flaxseeds, walnuts, chia seeds, or oily fish support general wellness.',
        'If bloating bothers you, easing back briefly on very salty packaged snacks and fizzy drinks may help you feel lighter.',
      ],
      safetyTip:
          'Foods support everyday wellness — they do not cure menstrual pain or medical conditions.',
    ),
  ];

  // ── 5. PAIN AND SELF-CARE ──────────────────────────────────────────────────
  static const List<CareArticle> painAndSelfCareArticles = [
    CareArticle(
      id: 'warm_compress',
      title: 'Warm compress and heating pad guidance',
      summary: 'Safe warmth can help relax tense lower abdominal or back muscles.',
      icon: Icons.thermostat_rounded,
      bgColor: AppColors.peachSoft,
      accentColor: AppColors.peachAccent,
      bullets: [
        'Wrap a warm water bottle or heating pad in a clean towel so it never sits directly on bare skin.',
        'Use gentle warmth (never scalding hot) for about 15–20 minutes at a time.',
        'Give your skin short breaks to avoid redness or burns.',
      ],
      safetyTip:
          'Never fall asleep with an electric heating pad switched on, and check skin comfort often.',
    ),
    CareArticle(
      id: 'gentle_stretching',
      title: 'Gentle stretching',
      summary: 'Slow, easy movement to release lower-back and hip tension.',
      icon: Icons.self_improvement_rounded,
      bgColor: AppColors.sageSoft,
      accentColor: AppColors.sageAccent,
      bullets: [
        'Try Child’s Pose, gentle knee-to-chest hugs, or Cat-Cow stretches for a few calm minutes.',
        'Move slowly and stop right away if any stretch feels sharp or uncomfortable.',
        'A relaxed 10–15 minute walk can also feel comforting when energy allows.',
      ],
    ),
    CareArticle(
      id: 'relaxation',
      title: 'Relaxation techniques',
      summary: 'Calm your nervous system when pain or mood swings feel heavy.',
      icon: Icons.air_rounded,
      bgColor: AppColors.lavenderSoft,
      accentColor: AppColors.lavenderDeep,
      bullets: [
        'Slow breathing: inhale gently for 4 seconds, pause softly for 2 seconds, exhale slowly for 6 seconds — repeat 5 times.',
        'Unwind with calm music, a warm shower, or quiet screen-free time.',
        'Write feelings in your FLEUVI Personal Health Diary to lighten mental clutter.',
      ],
    ),
    CareArticle(
      id: 'rest_and_sleep',
      title: 'Rest and sleep tips',
      summary: 'Helping your body recharge comfortably.',
      icon: Icons.bedtime_outlined,
      bgColor: AppColors.skySoft,
      accentColor: AppColors.skyAccent,
      bullets: [
        'Sleeping on your side with a pillow between your knees or curled gently can ease lower-back pressure.',
        'Try dimming screens 30 minutes before bed and keeping a consistent sleep time.',
        'Give yourself permission to slow down on heavy or fatigued days.',
      ],
    ),
    CareArticle(
      id: 'seek_medical_advice',
      title: 'When to seek medical advice',
      summary: 'Your comfort and safety matter — reach out to a doctor if you notice:',
      icon: Icons.medical_services_outlined,
      bgColor: AppColors.blushSoft,
      accentColor: AppColors.blushRose,
      isWarning: true,
      bullets: [
        'Soaking through one or more pads or tampons every hour for 2 or more hours in a row.',
        'Severe pain that stops you from daily activities, wakes you from sleep, or keeps getting worse.',
        'Bleeding that lasts longer than 7–8 days, or unexpected bleeding between periods.',
        'Periods stopping for several months (when not pregnant) or very sudden irregular changes.',
        'Foul-smelling discharge, burning, persistent itching, fever, or feeling faint/dizzy.',
        'Urgent care: sudden high fever, vomiting, rash, or dizziness while using a tampon or menstrual cup.',
      ],
      safetyTip:
          'FLEUVI provides educational information only — it cannot diagnose conditions or replace care from a qualified healthcare professional.',
    ),
  ];
}
