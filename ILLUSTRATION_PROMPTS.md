# Barosalaada — Brief-ka Sawir-qaadaha (Illustration Prompts)

> **Faylkan si toos ah ayaa loo soo saaray** (`dart run tool/build_assets.dart`) laga soo bilaabo `tool/assets/inventory.dart`.
> Qeexidda muuqaal kasta (SCENE) waa Ingiriisi si sawir-qaade kasta u fahmo; sharaxaadda dukumeentiguna waa Soomaali.
> **Go'aan (2026-12-07):** sawirrada waxaa lagu samaynayaa **AI** (CI-08 waa la cusboonaysiiyay); prompt-yada hoose ayaa la isticmaalayaa. Sawir kasta waa in dib-u-eege muuqaal ah iyo culimo ay ansixiyaan ka hor inta aan app-ka lagu darin.

## Sida loo isticmaalo

1. Samee **Dufcadda 0** marka hore: `character_master_reference.webp` iyo `character_hands_feet_reference.webp` (`MASTER_CHARACTER_GUIDE.md`). Culimada iyo milkiilaha ha ansixiyaan ka hor intaan sawirrada kale la bilaabin; kadib labadaba u isticmaal tixraac sawir kasta.
2. Sawir kasta = **STYLE + CHARACTER + ARROWS + SCENE + AVOID** (hoos). Qaybaha wadaagga ah waa isku mid sawir kasta; SCENE ayaa sawirka u gaar ah. Fallaadhaha iyo calaamadaha: `assets/images/icons/` iyo `assets/images/reference/arrow_system_sheet.svg`.
3. Isbarbardhigyada (sax/khalad): sawirka saxda ah marka hore, kadib kan khaldan oo leh isla kaamirada, booska iyo iftiinka.
4. **Waligaa ha rogin (mirror)** sawir midig/bidix — mid kasta si gaar ah u samee.
5. Sawir kasta: hubi faraha (5), lugaha, midig/bidix, xuduudaha dhaqidda — kadib `VISUAL_VERIFICATION_REPORT.md` raac. Ku kaydi WebP (tayada 85, ≤1440 px) magaca saxda ah.
6. Keen: master (PNG ama vector, 2048 px) + WebP app-ka. Kadib orod `dart run tool/build_assets.dart` — manifest-ku si toos ah ayuu u cusboonaysiinayaa.

**Dufcadaha:** 0 tixraac (2) → 1 weysada (15) → 2 khaladaadka weysada (16) → 3 salaadda (20) → 4 faahfaahin (8) → 5 khaladaadka salaadda (10). Dufcad kasta dib-u-eegis ayay maraysaa ka hor tan xigta.

## Qaybaha wadaagga ah

```text
STYLE: modern educational illustration, clean semi-realistic rendering, natural human anatomy and proportions, soft even studio light from the upper left, gentle shadows only, minimal plain warm-neutral background (#F1ECE3) with at most a simple floor line or prayer mat, crisp clean edges, high detail on hands, fingers, feet and joints, 4:3 landscape, 1440x1080. No text, letters, numbers, calligraphy, logos, watermarks or decorative patterns.
```

```text
CHARACTER (identical in every image): the same adult Muslim man, about 35, medium-brown skin, short neat black beard, short black hair, calm neutral expression with simplified facial features, average build; plain off-white ankle-length long-sleeved thobe (#EDE6D8), plain white knitted kufi, barefoot. Same face, beard, body proportions, clothing colours and lighting as the master reference images.
```

```text
ARROWS AND MARKS: correct movement = solid green #1B7A4A arrow with a thin white outline; incorrect = red #B3261E; caution = amber #8A5300. Straight arrows for direction, curved arrows for rotation, dashed curved arrow for wiping. Highlight zones: soft translucent gold #F5BF6B (~35%) with a thin dashed amber outline. Arrows and highlights never cover hands, fingers, feet or joints.
```

```text
AVOID: extra, missing or fused fingers or toes; twisted or impossible joints; left and right hands swapped; mirrored image; cartoon exaggeration; heavy or dramatic shadows; background clutter; any text; religious symbols or calligraphy; tight or revealing clothing; anything between navel and knee uncovered; other people.
```

## Dufcad 0 — Tixraac jilaha (marka hore)

### `character_master_reference.webp`

- **ID:** `img.character.master_reference` · **Meesha:** `assets/images/characters/character_master_reference.webp`
- **Nuxurka:** —
- **Tixraac:** midna (kani waa tixraaca)
- **Calaamad:** none

```text
SCENE: Character turnaround sheet on a plain light background: the same man in four views side by side — front, right side profile, back, and front three-quarter — standing upright, arms relaxed at the sides, feet slightly apart. Below, a small colour swatch row of his skin, thobe, kufi and beard colours. Even spacing, identical scale in every view, full body visible from head to feet.
```

### `character_hands_feet_reference.webp`

- **ID:** `img.character.hands_feet_reference` · **Meesha:** `assets/images/characters/character_hands_feet_reference.webp`
- **Nuxurka:** —
- **Tixraac:** midna (kani waa tixraaca)
- **Calaamad:** none

```text
SCENE: Anatomy reference sheet of the same character's right and left hands and feet on a plain light background: open palm, back of hand, side view of the hand with all five fingers clearly separated, forearm with the elbow joint, foot from the side showing heel and ankle bone, sole of the foot, top of the foot with five toes. Sleeves rolled above the elbow, thobe hem lifted above the ankle. Neutral even lighting.
```

## Dufcad 1 — Tallaabooyinka weysada

### `wudu_intention.webp`

- **ID:** `img.wudu.intention` · **Meesha:** `assets/images/wudu/steps/wudu_intention.webp`
- **Nuxurka:** `wudu.step.intention`, `wudu.item.niyyah` · **Spec:** `ill.wudu.intention.main`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Introductory scene: the character stands calmly in front of a simple wall-mounted tap over a low basin, arms relaxed at his sides, sleeves not yet rolled, looking down at the basin with a calm neutral expression. No hand gesture, no symbol, no speech. Full body, three-quarter front view.
```

### `wudu_bismillah.webp`

- **ID:** `img.wudu.bismillah` · **Meesha:** `assets/images/wudu/steps/wudu_bismillah.webp`
- **Nuxurka:** `wudu.step.bismillah`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: The character at the same basin, rolling his right sleeve above the elbow with his left hand, about to begin. Mouth closed or barely parted, neutral expression; no speech bubble or text. Medium shot, waist up, three-quarter front view.
```

### `wudu_wash_hands.webp`

- **ID:** `img.wudu.wash_hands` · **Meesha:** `assets/images/wudu/steps/wudu_wash_hands.webp`
- **Nuxurka:** `wudu.step.wash_hands` · **Spec:** `ill.wudu.wash_hands.main`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Close-up of both hands under a stream of water from the tap, rubbing palm against palm with the fingers interlaced; wrists visible and wet up to the wrist line. A subtle highlight band marks the wrist boundary. Curved green arrows circle around the hands showing rubbing.
```

### `wudu_rinse_mouth.webp`

- **ID:** `img.wudu.rinse_mouth` · **Meesha:** `assets/images/wudu/steps/wudu_rinse_mouth.webp`
- **Nuxurka:** `wudu.step.rinse_mouth` · **Spec:** `ill.wudu.rinse_mouth.main`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Side profile, head and shoulders: the character cups water in his RIGHT hand and brings it to his mouth. A short straight green arrow goes from the cupped hand to the lips. Face neutral, eyes open.
```

### `wudu_rinse_nose.webp`

- **ID:** `img.wudu.rinse_nose` · **Meesha:** `assets/images/wudu/steps/wudu_rinse_nose.webp`
- **Nuxurka:** `wudu.step.rinse_nose` · **Spec:** `ill.wudu.rinse_nose.main`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Two-panel side-profile close-up of the head. Left panel: RIGHT hand cupping water at the nostrils, small upward green arrow. Right panel: LEFT hand thumb and index finger lightly at the nose as water is blown out, small downward green arrow. Same camera in both panels.
```

### `wudu_wash_face.webp`

- **ID:** `img.wudu.wash_face` · **Meesha:** `assets/images/wudu/steps/wudu_wash_face.webp`
- **Nuxurka:** `wudu.step.wash_face`, `wudu.item.fard_list` · **Spec:** `ill.wudu.wash_face.main`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Front view, head and shoulders: both hands spread water over the face from the forehead downward. A soft translucent highlight outlines the full washing area — from the normal hairline to beneath the chin and beard, and from one ear lobe to the other (ears themselves not included). Two straight green arrows run from forehead to chin. Beard visibly wet.
```

### `wudu_wash_right_arm.webp`

- **ID:** `img.wudu.wash_right_arm` · **Meesha:** `assets/images/wudu/steps/wudu_wash_right_arm.webp`
- **Nuxurka:** `wudu.step.wash_arms`, `wudu.item.fard_list` · **Spec:** `ill.wudu.wash_arms.main`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Side close-up of the RIGHT forearm held over the basin, sleeve rolled well above the elbow; the LEFT hand pours and rubs water along it. Wet skin covers the whole forearm from fingertips to slightly above the elbow joint. The elbow is circled by a soft highlight. One long green arrow runs from the fingertips to the elbow along the forearm.
```

### `wudu_wash_left_arm.webp`

- **ID:** `img.wudu.wash_left_arm` · **Meesha:** `assets/images/wudu/steps/wudu_wash_left_arm.webp`
- **Nuxurka:** `wudu.step.wash_arms`, `wudu.item.fard_list` · **Spec:** `ill.wudu.wash_arms.main`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Same framing as the right-arm image but for the LEFT forearm, washed by the RIGHT hand. Sleeve above the elbow, whole forearm wet to slightly above the elbow, soft highlight on the elbow, one long green arrow from fingertips to elbow. Do not mirror the right-arm image — redraw so the correct hand is shown.
```

### `wudu_wipe_head.webp`

- **ID:** `img.wudu.wipe_head` · **Meesha:** `assets/images/wudu/steps/wudu_wipe_head.webp`
- **Nuxurka:** `wudu.step.wipe_head`, `wudu.item.fard_list` · **Spec:** `ill.wudu.wipe_head.main`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Side profile, head and shoulders, kufi removed and set aside: both wet hands placed at the front hairline, fingers together, sweeping back over the top of the head toward the nape. A dashed green curved arrow arcs from front to back over the head, and a thinner one returns. Hair visibly damp under the hands. (Minimum is wiping any part of the head; this shows the complete sunnah form.)
```

### `wudu_wipe_ears.webp`

- **ID:** `img.wudu.wipe_ears` · **Meesha:** `assets/images/wudu/steps/wudu_wipe_ears.webp`
- **Nuxurka:** `wudu.step.wipe_ears` · **Spec:** `ill.wudu.wipe_ears.main`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Close-up of the right side of the head: the right index finger traces the inside folds of the ear while the right thumb wipes behind the ear. A small curved green arrow follows the ear rim. Fingernails, all five fingers countable.
```

### `wudu_wash_right_foot.webp`

- **ID:** `img.wudu.wash_right_foot` · **Meesha:** `assets/images/wudu/steps/wudu_wash_right_foot.webp`
- **Nuxurka:** `wudu.step.wash_feet`, `wudu.item.fard_list` · **Spec:** `ill.wudu.wash_feet.main`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Side close-up of the RIGHT foot raised over a low basin or foot tap, thobe hem lifted above the ankle. The LEFT hand rubs water over the foot. Whole foot wet including the heel and slightly above the ankle bone; heel and ankle carry soft highlights. Green arrow from the toes back to the ankle.
```

### `wudu_wash_left_foot.webp`

- **ID:** `img.wudu.wash_left_foot` · **Meesha:** `assets/images/wudu/steps/wudu_wash_left_foot.webp`
- **Nuxurka:** `wudu.step.wash_feet`, `wudu.item.fard_list` · **Spec:** `ill.wudu.wash_feet.main`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Same framing as the right-foot image but for the LEFT foot, rubbed with the LEFT hand. Whole foot, heel and ankle wet with soft highlights on heel and ankle, green arrow from toes to ankle. Redraw, do not mirror.
```

### `wudu_takhlil_fingers_toes.webp`

- **ID:** `img.wudu.takhlil` · **Meesha:** `assets/images/wudu/steps/wudu_takhlil_fingers_toes.webp`
- **Nuxurka:** `wudu.item.sunnah_list`, `wudu.step.wash_feet`, `wudu.step.wash_hands`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Two-panel close-up. Left: the fingers of both hands interlaced under the water. Right: the LEFT little finger passing between the toes of the RIGHT foot, from the little toe toward the big toe. Tiny green arrows between the digits. Each hand clearly has five fingers, each foot five toes.
```

### `wudu_complete.webp`

- **ID:** `img.wudu.complete` · **Meesha:** `assets/images/wudu/steps/wudu_complete.webp`
- **Nuxurka:** `wudu.guide.complete`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Full body, three-quarter front view: the character stands relaxed after finishing, sleeves being rolled down, face, beard, forearms and feet slightly damp, tap closed. Calm neutral expression. No symbols.
```

### `wudu_dua_after.webp`

- **ID:** `img.wudu.dua_after` · **Meesha:** `assets/images/wudu/steps/wudu_dua_after.webp`
- **Nuxurka:** `wudu.step.dua_after`, `wudu.item.dua_after`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none · **Fiiro:** Any hand or gaze gesture for this supplication must be confirmed by the scholar before drawing; the default is no gesture.

```text
SCENE: Full body, front view, standing calmly with arms relaxed at the sides after wudu, mouth closed or barely parted, neutral expression. No raised finger, no raised hands, no text or speech bubble.
```

## Dufcad 2 — Khaladaadka weysada

### `mistake_wudu_face_correct.webp`

- **ID:** `img.wudu.mistake_face_correct` · **Meesha:** `assets/images/wudu/mistakes/mistake_wudu_face_correct.webp`
- **Nuxurka:** `wudu.mistake.face_incomplete`, `wudu.step.wash_face` · **Spec:** `ill.wudu.face.correct`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** check

```text
SCENE: Front view of the head: the entire face area shown evenly wet and glistening, from hairline to under the chin and from ear lobe to ear lobe. Green check marker in the top corner.
```

### `mistake_wudu_face_incomplete.webp`

- **ID:** `img.wudu.mistake_face_incorrect` · **Meesha:** `assets/images/wudu/mistakes/mistake_wudu_face_incomplete.webp`
- **Nuxurka:** `wudu.mistake.face_incomplete`, `wudu.step.wash_face` · **Spec:** `ill.wudu.face.incorrect`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`, iyo sawirka saxda ah ee lammaanaha
- **Calaamad:** cross

```text
SCENE: Identical framing: most of the face wet, but a strip at the hairline/temples and the area under the chin remain dry (matte skin), circled with a red highlight. Red cross marker in the top corner. Same camera, pose and lighting as the correct image; only the taught point differs.
```

### `mistake_wudu_arm_correct.webp`

- **ID:** `img.wudu.mistake_arm_correct` · **Meesha:** `assets/images/wudu/mistakes/mistake_wudu_arm_correct.webp`
- **Nuxurka:** `wudu.step.wash_arms`, `wudu.item.fard_list`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** check

```text
SCENE: Side close-up of the RIGHT forearm, sleeve above the elbow, evenly wet from fingertips to above the elbow. Green check marker in the top corner.
```

### `mistake_wudu_arm_dry_patch.webp`

- **ID:** `img.wudu.mistake_arm_incorrect` · **Meesha:** `assets/images/wudu/mistakes/mistake_wudu_arm_dry_patch.webp`
- **Nuxurka:** `wudu.step.wash_arms`, `wudu.item.fard_list`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`, iyo sawirka saxda ah ee lammaanaha
- **Calaamad:** cross

```text
SCENE: Identical framing: the forearm wet except one dry patch on the outer forearm (matte skin), circled with a red highlight. Red cross marker in the top corner. Same camera, pose and lighting as the correct image; only the taught point differs.
```

### `mistake_wudu_elbow_correct.webp`

- **ID:** `img.wudu.mistake_elbow_correct` · **Meesha:** `assets/images/wudu/mistakes/mistake_wudu_elbow_correct.webp`
- **Nuxurka:** `wudu.mistake.elbows_missed`, `wudu.step.wash_arms` · **Spec:** `ill.wudu.elbows.correct`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** check

```text
SCENE: Side close-up of the RIGHT bent arm, sleeve rolled high: wet skin continues over the elbow point and a little above it. Green check marker in the top corner.
```

### `mistake_wudu_elbow_dry.webp`

- **ID:** `img.wudu.mistake_elbow_incorrect` · **Meesha:** `assets/images/wudu/mistakes/mistake_wudu_elbow_dry.webp`
- **Nuxurka:** `wudu.mistake.elbows_missed`, `wudu.step.wash_arms` · **Spec:** `ill.wudu.elbows.incorrect`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`, iyo sawirka saxda ah ee lammaanaha
- **Calaamad:** cross

```text
SCENE: Identical framing: wet skin ends a few centimetres below the elbow; the elbow point is dry and circled with a red highlight. Red cross marker in the top corner. Same camera, pose and lighting as the correct image; only the taught point differs.
```

### `mistake_wudu_ankle_correct.webp`

- **ID:** `img.wudu.mistake_ankle_correct` · **Meesha:** `assets/images/wudu/mistakes/mistake_wudu_ankle_correct.webp`
- **Nuxurka:** `wudu.step.wash_feet`, `wudu.item.fard_list`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** check

```text
SCENE: Side close-up of the RIGHT foot: wet up to and slightly above the ankle bone. Green check marker in the top corner.
```

### `mistake_wudu_ankle_dry.webp`

- **ID:** `img.wudu.mistake_ankle_incorrect` · **Meesha:** `assets/images/wudu/mistakes/mistake_wudu_ankle_dry.webp`
- **Nuxurka:** `wudu.step.wash_feet`, `wudu.item.fard_list`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`, iyo sawirka saxda ah ee lammaanaha
- **Calaamad:** cross

```text
SCENE: Identical framing: wet only to the top of the foot; the ankle bone is dry and circled in red. Red cross marker in the top corner. Same camera, pose and lighting as the correct image; only the taught point differs.
```

### `mistake_wudu_heel_correct.webp`

- **ID:** `img.wudu.mistake_heel_correct` · **Meesha:** `assets/images/wudu/mistakes/mistake_wudu_heel_correct.webp`
- **Nuxurka:** `wudu.mistake.heels_dry`, `wudu.step.wash_feet` · **Spec:** `ill.wudu.heels.correct`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** check

```text
SCENE: Rear three-quarter close-up of the RIGHT foot: the heel and the back of the ankle evenly wet. Green check marker in the top corner.
```

### `mistake_wudu_dry_heel.webp`

- **ID:** `img.wudu.mistake_heel_incorrect` · **Meesha:** `assets/images/wudu/mistakes/mistake_wudu_dry_heel.webp`
- **Nuxurka:** `wudu.mistake.heels_dry`, `wudu.step.wash_feet` · **Spec:** `ill.wudu.heels.incorrect`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`, iyo sawirka saxda ah ee lammaanaha
- **Calaamad:** cross

```text
SCENE: Identical framing: front of the foot wet, the heel dry (matte) and circled in red. Red cross marker in the top corner. Same camera, pose and lighting as the correct image; only the taught point differs.
```

### `mistake_wudu_head_correct.webp`

- **ID:** `img.wudu.mistake_head_correct` · **Meesha:** `assets/images/wudu/mistakes/mistake_wudu_head_correct.webp`
- **Nuxurka:** `wudu.mistake.head_not_wiped`, `wudu.step.wipe_head` · **Spec:** `ill.wudu.head.correct`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** check

```text
SCENE: Side view of the head without the kufi: the wet right hand rests on the hair at the top of the head. Green check marker in the top corner.
```

### `mistake_wudu_head_cap_only.webp`

- **ID:** `img.wudu.mistake_head_incorrect` · **Meesha:** `assets/images/wudu/mistakes/mistake_wudu_head_cap_only.webp`
- **Nuxurka:** `wudu.mistake.head_not_wiped`, `wudu.step.wipe_head` · **Spec:** `ill.wudu.head.incorrect`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`, iyo sawirka saxda ah ee lammaanaha
- **Calaamad:** cross

```text
SCENE: Identical framing, kufi worn: the wet hand wipes over the kufi only, the cap circled in red. Red cross marker in the top corner. Same camera, pose and lighting as the correct image; only the taught point differs.
```

### `mistake_wudu_nails_clean.webp`

- **ID:** `img.wudu.mistake_barrier_correct` · **Meesha:** `assets/images/wudu/mistakes/mistake_wudu_nails_clean.webp`
- **Nuxurka:** `wudu.mistake.barrier`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** check

```text
SCENE: Close-up of the back of the RIGHT hand under running water, clean natural nails, water beading over nails and skin. Green check marker in the top corner.
```

### `mistake_wudu_nails_barrier.webp`

- **ID:** `img.wudu.mistake_barrier_incorrect` · **Meesha:** `assets/images/wudu/mistakes/mistake_wudu_nails_barrier.webp`
- **Nuxurka:** `wudu.mistake.barrier` · **Spec:** `ill.wudu.barrier.incorrect`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`, iyo sawirka saxda ah ee lammaanaha
- **Calaamad:** cross

```text
SCENE: Identical framing: a thick paint/varnish layer on the nails, water beading off it, circled in red. (Use a neutral paint stain, not cosmetics styling.) Red cross marker in the top corner. Same camera, pose and lighting as the correct image; only the taught point differs.
```

### `mistake_wudu_water_moderate.webp`

- **ID:** `img.wudu.mistake_water_correct` · **Meesha:** `assets/images/wudu/mistakes/mistake_wudu_water_moderate.webp`
- **Nuxurka:** `wudu.mistake.wasting_water`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** check

```text
SCENE: Medium shot of the hands under the tap with a thin, gentle stream of water. Green check marker in the top corner.
```

### `mistake_wudu_water_wasted.webp`

- **ID:** `img.wudu.mistake_water_incorrect` · **Meesha:** `assets/images/wudu/mistakes/mistake_wudu_water_wasted.webp`
- **Nuxurka:** `wudu.mistake.wasting_water`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`, iyo sawirka saxda ah ee lammaanaha
- **Calaamad:** caution

```text
SCENE: Identical framing: the tap fully open, water splashing far beyond the hands and overflowing the basin; amber (not red) highlight. Amber caution marker (not a red cross) in the top corner. Same camera, pose and lighting as the correct image; only the taught point differs.
```

## Dufcad 3 — Tallaabooyinka salaadda

### `salah_niyyah.webp`

- **ID:** `img.salah.niyyah` · **Meesha:** `assets/images/salah/steps/salah_niyyah.webp`
- **Nuxurka:** `salah.action.niyyah`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Full body, front view on a plain prayer mat: standing upright, arms relaxed at the sides, a small heart symbol on the chest. No arrows, no text.
```

### `salah_standing_before.webp`

- **ID:** `img.salah.standing_before` · **Meesha:** `assets/images/salah/steps/salah_standing_before.webp`
- **Nuxurka:** `salah.item.validity_conditions`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Full body, front three-quarter view on a plain prayer mat: standing upright, feet a natural shoulder-width apart, arms relaxed at the sides, eyes lowered toward the mat. Clean, minimal background.
```

### `salah_takbir.webp`

- **ID:** `img.salah.takbir` · **Meesha:** `assets/images/salah/steps/salah_takbir.webp`
- **Nuxurka:** `salah.action.takbiratul_ihram` · **Spec:** `ill.salah.takbiratul_ihram.main`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Full body, front view: hands raised so the palms face forward (qibla), fingertips level with the top of the ears, thumbs level with the earlobes, palms level with the shoulders, fingers moderately spread. Elbows relaxed. Eyes on the place of prostration.
```

### `salah_raising_hands.webp`

- **ID:** `img.salah.raising_hands` · **Meesha:** `assets/images/salah/steps/salah_raising_hands.webp`
- **Nuxurka:** `salah.action.takbiratul_ihram`, `salah.item.hayat`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Side view, full body: the hands shown mid-way rising from the sides toward shoulder level (a faint ghost of the starting position at the sides). Straight green upward arrows beside the hands.
```

### `salah_qiyam.webp`

- **ID:** `img.salah.qiyam` · **Meesha:** `assets/images/salah/steps/salah_qiyam.webp`
- **Nuxurka:** `salah.action.qiyam`, `salah.action.istiftah`, `salah.action.taawwudh`, `salah.action.fatiha`, `salah.action.ameen`, `salah.action.surah` · **Spec:** `ill.salah.qiyam.main`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Full body, front three-quarter view: upright standing, the RIGHT hand placed over the LEFT wrist/forearm, both below the chest and above the navel. Head slightly lowered, eyes toward the place of prostration (a small subtle arrow from eyes to the mat).
```

### `salah_hand_placement.webp`

- **ID:** `img.salah.hand_placement` · **Meesha:** `assets/images/salah/steps/salah_hand_placement.webp`
- **Nuxurka:** `salah.action.qiyam`, `salah.item.hayat`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Close-up of the torso, front view: the RIGHT hand clasps the LEFT wrist, resting below the chest and above the navel. All ten fingers countable; thobe folds natural.
```

### `salah_ruku.webp`

- **ID:** `img.salah.ruku` · **Meesha:** `assets/images/salah/steps/salah_ruku.webp`
- **Nuxurka:** `salah.action.ruku` · **Spec:** `ill.salah.ruku.main`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Strict side view, full body: bowing with the back flat and horizontal, head in line with the back (not raised or dropped), legs straight, palms gripping the knees with fingers spread. A curved green arrow from the standing head position forward and down to the ruku head position.
```

### `salah_rising_from_ruku.webp`

- **ID:** `img.salah.rising_from_ruku` · **Meesha:** `assets/images/salah/steps/salah_rising_from_ruku.webp`
- **Nuxurka:** `salah.action.itidal`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Side view, full body, mid-movement from ruku to standing, hands rising to shoulder level, a faint ghost of the ruku posture behind. Green curved arrow upward from ruku to standing.
```

### `salah_itidal.webp`

- **ID:** `img.salah.itidal` · **Meesha:** `assets/images/salah/steps/salah_itidal.webp`
- **Nuxurka:** `salah.action.itidal` · **Spec:** `ill.salah.itidal.main`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Side view, full body: standing fully upright and still after ruku, back straight, arms relaxed at the sides (not folded). No arrow.
```

### `salah_moving_to_sujud.webp`

- **ID:** `img.salah.moving_to_sujud` · **Meesha:** `assets/images/salah/steps/salah_moving_to_sujud.webp`
- **Nuxurka:** `salah.action.sujud_first`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Side view, three-step strip in one image: (1) knees touching the mat, (2) hands placed on the mat, (3) forehead and nose down. Small numerals are NOT drawn; instead three small green dots of increasing size mark the order, and one curved green arrow descends from standing to sujud.
```

### `salah_sujud.webp`

- **ID:** `img.salah.sujud` · **Meesha:** `assets/images/salah/steps/salah_sujud.webp`
- **Nuxurka:** `salah.action.sujud_first`, `salah.action.sujud_second` · **Spec:** `ill.salah.sujud.main`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none · **Fiiro:** Used for both the first and the second sujud (identical posture).

```text
SCENE: Strict side view, full body in sujud: bare forehead and nose on the mat, palms flat level with the shoulders with fingers together pointing to the qibla, elbows lifted off the ground and away from the sides, belly away from the thighs, hips higher than the head, knees on the mat, toes bent with their undersides on the mat pointing to the qibla. Seven small green dots mark forehead, two palms, two knees and the toes of both feet.
```

### `salah_jalsa.webp`

- **ID:** `img.salah.jalsa` · **Meesha:** `assets/images/salah/steps/salah_jalsa.webp`
- **Nuxurka:** `salah.action.jalsa_between` · **Spec:** `ill.salah.jalsa.main`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Side view, full body, iftirash: sitting on the LEFT foot laid flat under him, RIGHT foot upright with toes bent toward the qibla, back straight, both hands resting flat on the thighs near the knees.
```

### `salah_rising_next_rakah.webp`

- **ID:** `img.salah.rising_next_rakah` · **Meesha:** `assets/images/salah/steps/salah_rising_next_rakah.webp`
- **Nuxurka:** `salah.action.jalsat_istiraha`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Side view, two-pose strip: (1) brief iftirash sitting after the second sujud, (2) rising with both palms pushing on the mat. Curved green arrow upward toward standing.
```

### `salah_tashahhud_first.webp`

- **ID:** `img.salah.tashahhud_first` · **Meesha:** `assets/images/salah/steps/salah_tashahhud_first.webp`
- **Nuxurka:** `salah.action.first_tashahhud` · **Spec:** `ill.salah.tashahhud_first.main`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Side view, full body in iftirash: LEFT hand flat on the left thigh with fingers together; RIGHT hand on the right thigh, fingers closed except the index finger extended and slightly raised. Small green arrow near the index finger.
```

### `salah_iftirash.webp`

- **ID:** `img.salah.iftirash` · **Meesha:** `assets/images/salah/steps/salah_iftirash.webp`
- **Nuxurka:** `salah.action.jalsa_between`, `salah.action.first_tashahhud`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Rear three-quarter close-up of the lower body: sitting on the LEFT foot laid flat, RIGHT foot vertical with toes bent pointing forward (qibla). Highlight around the feet.
```

### `salah_tawarruk.webp`

- **ID:** `img.salah.tawarruk` · **Meesha:** `assets/images/salah/steps/salah_tawarruk.webp`
- **Nuxurka:** `salah.action.final_sitting`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Rear three-quarter view, full body: seated with the left hip on the mat, the LEFT foot extended out under the right shin to the right side, RIGHT foot upright with toes toward the qibla. Small green arrow showing the left foot sliding out to the right.
```

### `salah_tashahhud_final.webp`

- **ID:** `img.salah.tashahhud_final` · **Meesha:** `assets/images/salah/steps/salah_tashahhud_final.webp`
- **Nuxurka:** `salah.action.final_tashahhud`, `salah.action.salawat_final`, `salah.action.final_dua` · **Spec:** `ill.salah.tashahhud_final.main`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Side view, full body in tawarruk: hands on thighs, LEFT hand flat, RIGHT hand closed with the index finger extended. Calm posture, eyes toward the finger.
```

### `salah_qunut.webp`

- **ID:** `img.salah.qunut` · **Meesha:** `assets/images/salah/steps/salah_qunut.webp`
- **Nuxurka:** `salah.action.qunut` · **Spec:** `ill.salah.qunut.main`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Front three-quarter view, full body standing upright (i'tidal) with both hands raised in front of the chest, palms open and facing upward, hands slightly apart. Calm expression. No arrow.
```

### `salah_taslim_right.webp`

- **ID:** `img.salah.taslim_right` · **Meesha:** `assets/images/salah/steps/salah_taslim_right.webp`
- **Nuxurka:** `salah.action.taslim_first`, `salah.sahw.step.taslim` · **Spec:** `ill.salah.taslim.main`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Front view, seated in tawarruk, upper body: head turned to HIS right so his right cheek faces the viewer-side behind him; hands on thighs. A curved green arrow from the front of the face around to his right.
```

### `salah_taslim_left.webp`

- **ID:** `img.salah.taslim_left` · **Meesha:** `assets/images/salah/steps/salah_taslim_left.webp`
- **Nuxurka:** `salah.action.taslim_second`, `salah.sahw.step.taslim` · **Spec:** `ill.salah.taslim.main`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Same framing as the taslim-right image, head turned to HIS left, curved green arrow around to his left. Redraw, never mirror.
```

### `salah_sujud_sahw.webp`

- **ID:** `img.salah.sujud_sahw` · **Meesha:** `assets/images/salah/steps/salah_sujud_sahw.webp`
- **Nuxurka:** `salah.guide.sahw`, `salah.sahw.step.first_sujud`, `salah.sahw.step.second_sujud`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Side view, four small poses in a row, identical scale: (1) final sitting (tawarruk), (2) sujud, (3) sitting, (4) sujud. Thin green arrows between the poses. No numbers or text.
```

### `salah_sahw_tashahhud.webp`

- **ID:** `img.salah.sahw_tashahhud` · **Meesha:** `assets/images/salah/steps/salah_sahw_tashahhud.webp`
- **Nuxurka:** `salah.sahw.step.after_tashahhud`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Side view, full body in iftirash (not tawarruk): sitting on the left foot, right foot upright, hands on the thighs, right index finger raised.
```

### `salah_sahw_sitting.webp`

- **ID:** `img.salah.sahw_sitting` · **Meesha:** `assets/images/salah/steps/salah_sahw_sitting.webp`
- **Nuxurka:** `salah.sahw.step.sitting`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Side view: a faint small sujud pose, then the full sitting pose between the prostrations, with a green upward arrow between them.
```

## Dufcad 4 — Faahfaahinta salaadda

### `salah_index_finger.webp`

- **ID:** `img.salah.index_finger` · **Meesha:** `assets/images/salah/details/salah_index_finger.webp`
- **Nuxurka:** `salah.action.final_tashahhud`, `salah.action.first_tashahhud`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Top-down close-up of both thighs: RIGHT hand on the right thigh with little, ring and middle fingers folded, the thumb resting beside the index finger, the index finger extended and slightly raised; LEFT hand flat with fingers together on the left thigh. Small green arrow by the index finger.
```

### `salah_detail_ruku_hands.webp`

- **ID:** `img.salah.detail_ruku_hands` · **Meesha:** `assets/images/salah/details/salah_detail_ruku_hands.webp`
- **Nuxurka:** `salah.action.ruku`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Side close-up of the RIGHT knee and hand in ruku: palm over the kneecap, five fingers spread around the knee. Highlight ring on the knee.
```

### `salah_detail_sujud_hands.webp`

- **ID:** `img.salah.detail_sujud_hands` · **Meesha:** `assets/images/salah/details/salah_detail_sujud_hands.webp`
- **Nuxurka:** `salah.action.sujud_first`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Front-low close-up of the head and hands in sujud: both palms flat on the mat level with the shoulders, fingers together pointing forward. Highlights on both palms.
```

### `salah_detail_sujud_toes.webp`

- **ID:** `img.salah.detail_sujud_toes` · **Meesha:** `assets/images/salah/details/salah_detail_sujud_toes.webp`
- **Nuxurka:** `salah.action.sujud_first`, `salah.mistake.feet_lifted`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Rear close-up of both feet in sujud: heels up, toes bent so their pads press the mat, pointing forward. Highlight on the toe pads.
```

### `salah_detail_sujud_knees.webp`

- **ID:** `img.salah.detail_sujud_knees` · **Meesha:** `assets/images/salah/details/salah_detail_sujud_knees.webp`
- **Nuxurka:** `salah.action.sujud_first`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none · **Fiiro:** The sunnah spacing between knees/feet is left to the scholar; do not depict a specific distance until confirmed.

```text
SCENE: Side close-up of the knees on the mat in sujud, thobe covering the legs. Highlight on the knees.
```

### `salah_detail_sujud_forehead.webp`

- **ID:** `img.salah.detail_sujud_forehead` · **Meesha:** `assets/images/salah/details/salah_detail_sujud_forehead.webp`
- **Nuxurka:** `salah.action.sujud_first`, `salah.mistake.forehead_covered`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Strict side close-up of the head in sujud, kufi pushed back so the forehead skin touches the mat, the nose tip touching the mat. Highlight on forehead and nose.
```

### `salah_detail_sujud_elbows.webp`

- **ID:** `img.salah.detail_sujud_elbows` · **Meesha:** `assets/images/salah/details/salah_detail_sujud_elbows.webp`
- **Nuxurka:** `salah.action.sujud_first`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none · **Fiiro:** Men's form. The women's form differs (D-04) and needs its own asset after review.

```text
SCENE: Front three-quarter close-up of the upper body in sujud: forearms raised off the mat, elbows away from the ribs. Highlight on the elbows.
```

### `salah_detail_sujud_contact.webp`

- **ID:** `img.salah.detail_sujud_contact` · **Meesha:** `assets/images/salah/details/salah_detail_sujud_contact.webp`
- **Nuxurka:** `salah.action.sujud_first`, `salah.item.pillars`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** none

```text
SCENE: Side view, full body in sujud with seven soft highlight zones: forehead+nose, both palms, both knees, toes of both feet. No numbers or text.
```

## Dufcad 5 — Khaladaadka salaadda

### `mistake_salah_gaze_correct.webp`

- **ID:** `img.salah.mistake_gaze_correct` · **Meesha:** `assets/images/salah/mistakes/mistake_salah_gaze_correct.webp`
- **Nuxurka:** `salah.mistake.looking_around`, `salah.action.qiyam`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** check

```text
SCENE: Front three-quarter view in qiyam, head slightly lowered, gaze to the place of prostration. Green check marker in the top corner.
```

### `mistake_salah_gaze_looking_around.webp`

- **ID:** `img.salah.mistake_gaze_incorrect` · **Meesha:** `assets/images/salah/mistakes/mistake_salah_gaze_looking_around.webp`
- **Nuxurka:** `salah.mistake.looking_around`, `salah.action.qiyam`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`, iyo sawirka saxda ah ee lammaanaha
- **Calaamad:** caution

```text
SCENE: Identical framing: the head turned to the side, chest still facing the qibla; amber highlight on the head. Amber caution marker (not a red cross) in the top corner. Same camera, pose and lighting as the correct image; only the taught point differs.
```

### `mistake_salah_ruku_correct.webp`

- **ID:** `img.salah.mistake_ruku_correct` · **Meesha:** `assets/images/salah/mistakes/mistake_salah_ruku_correct.webp`
- **Nuxurka:** `salah.action.ruku` · **Spec:** `ill.salah.ruku.correct`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** check · **Fiiro:** Phase 3 spec described "calm vs hasty" ruku; haste cannot be shown in a still image, so tranquility is covered by explain_salah_tumaninah and this pair shows the minimum bow.

```text
SCENE: Strict side view: ruku with flat back, palms on the knees. Green check marker in the top corner.
```

### `mistake_salah_ruku_insufficient.webp`

- **ID:** `img.salah.mistake_ruku_incorrect` · **Meesha:** `assets/images/salah/mistakes/mistake_salah_ruku_insufficient.webp`
- **Nuxurka:** `salah.action.ruku` · **Spec:** `ill.salah.ruku.incorrect`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`, iyo sawirka saxda ah ee lammaanaha
- **Calaamad:** cross · **Fiiro:** Phase 3 spec described "calm vs hasty" ruku; haste cannot be shown in a still image, so tranquility is covered by explain_salah_tumaninah and this pair shows the minimum bow.

```text
SCENE: Identical framing: only a slight forward lean, hands hanging well above the knees; red highlight on the gap between hands and knees. Red cross marker in the top corner. Same camera, pose and lighting as the correct image; only the taught point differs.
```

### `mistake_salah_itidal_correct.webp`

- **ID:** `img.salah.mistake_itidal_correct` · **Meesha:** `assets/images/salah/mistakes/mistake_salah_itidal_correct.webp`
- **Nuxurka:** `salah.mistake.incomplete_itidal`, `salah.action.itidal` · **Spec:** `ill.salah.itidal.correct`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** check

```text
SCENE: Strict side view: fully upright after ruku, arms at the sides. Green check marker in the top corner.
```

### `mistake_salah_itidal_incomplete.webp`

- **ID:** `img.salah.mistake_itidal_incorrect` · **Meesha:** `assets/images/salah/mistakes/mistake_salah_itidal_incomplete.webp`
- **Nuxurka:** `salah.mistake.incomplete_itidal`, `salah.action.itidal` · **Spec:** `ill.salah.itidal.incorrect`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`, iyo sawirka saxda ah ee lammaanaha
- **Calaamad:** cross

```text
SCENE: Identical framing: back still inclined forward about halfway between ruku and standing; red highlight on the bent back. Red cross marker in the top corner. Same camera, pose and lighting as the correct image; only the taught point differs.
```

### `mistake_salah_forehead_correct.webp`

- **ID:** `img.salah.mistake_forehead_correct` · **Meesha:** `assets/images/salah/mistakes/mistake_salah_forehead_correct.webp`
- **Nuxurka:** `salah.mistake.forehead_covered`, `salah.action.sujud_first` · **Spec:** `ill.salah.forehead.correct`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** check

```text
SCENE: Side close-up of the head in sujud, bare forehead skin on the mat. Green check marker in the top corner.
```

### `mistake_salah_forehead_covered.webp`

- **ID:** `img.salah.mistake_forehead_incorrect` · **Meesha:** `assets/images/salah/mistakes/mistake_salah_forehead_covered.webp`
- **Nuxurka:** `salah.mistake.forehead_covered`, `salah.action.sujud_first` · **Spec:** `ill.salah.forehead.incorrect`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`, iyo sawirka saxda ah ee lammaanaha
- **Calaamad:** cross

```text
SCENE: Identical framing: a kufi pulled down over the entire forehead so no forehead skin touches the mat; red highlight. Red cross marker in the top corner. Same camera, pose and lighting as the correct image; only the taught point differs.
```

### `mistake_salah_feet_correct.webp`

- **ID:** `img.salah.mistake_feet_correct` · **Meesha:** `assets/images/salah/mistakes/mistake_salah_feet_correct.webp`
- **Nuxurka:** `salah.mistake.feet_lifted`, `salah.action.sujud_first` · **Spec:** `ill.salah.feet.correct`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`
- **Calaamad:** check

```text
SCENE: Side close-up of the legs in sujud: toes bent, pads on the mat. Green check marker in the top corner.
```

### `mistake_salah_feet_lifted.webp`

- **ID:** `img.salah.mistake_feet_incorrect` · **Meesha:** `assets/images/salah/mistakes/mistake_salah_feet_lifted.webp`
- **Nuxurka:** `salah.mistake.feet_lifted`, `salah.action.sujud_first` · **Spec:** `ill.salah.feet.incorrect`
- **Tixraac:** `character_master_reference.webp`, `character_hands_feet_reference.webp`, iyo sawirka saxda ah ee lammaanaha
- **Calaamad:** cross

```text
SCENE: Identical framing: both feet raised in the air above the mat; red highlight on the gap. Red cross marker in the top corner. Same camera, pose and lighting as the correct image; only the taught point differs.
```

