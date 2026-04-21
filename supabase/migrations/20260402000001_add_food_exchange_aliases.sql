-- Add aliases column to food_exchanges for English cut-name matching.
-- FEL item names use Filipino anatomical terms (Paypay, Tagiliran, Kasim, etc.)
-- that the fuzzy scorer cannot map from English recipe ingredients.
-- Aliases store common English names so _best_fel_match() can score them +2.

ALTER TABLE food_exchanges
  ADD COLUMN IF NOT EXISTS aliases TEXT[] DEFAULT NULL;

-- ── BEEF ─────────────────────────────────────────────────────────────────────

UPDATE food_exchanges SET aliases = ARRAY['shank','beef shank']
  WHERE item_name = 'Beef, Kenchi (Shank)';

UPDATE food_exchanges SET aliases = ARRAY['round','round steak','beef round','pierna']
  WHERE item_name = 'Beef, Pierna corta at pierna larga (Round)';

UPDATE food_exchanges SET aliases = ARRAY['tenderloin','solomilyo','solomillo']
  WHERE item_name = 'Beef, Solomilyo (Tenderloin)';

UPDATE food_exchanges SET aliases = ARRAY['porterhouse','t-bone','t bone']
  WHERE item_name = 'Beef, Tagiliran, gitna (Porterhouse steak)';

UPDATE food_exchanges SET aliases = ARRAY['sirloin','tagiliran']
  WHERE item_name = 'Beef, Tagiliran, hulihan (Sirloin)';

UPDATE food_exchanges SET aliases = ARRAY['chuck','chuck roast','beef chuck','paypay']
  WHERE item_name = 'Beef, Paypay, laman (Chuck, lean)';

UPDATE food_exchanges SET aliases = ARRAY['brisket','pecho']
  WHERE item_name = 'Beef, Punta y pecho (Brisket)';

UPDATE food_exchanges SET aliases = ARRAY['flank','flank steak','camto']
  WHERE item_name = 'Beef, Camto (Flank)';

-- "Plate" is also known as short plate / beef ribs in recipes
UPDATE food_exchanges SET aliases = ARRAY['beef plate','beef tadyang']
  WHERE item_name = 'Beef, Tadyang (Plate)';

-- ── PORK ─────────────────────────────────────────────────────────────────────

UPDATE food_exchanges SET aliases = ARRAY['pork tenderloin','lomo']
  WHERE item_name = 'Pork, Lomo (Tenderloin)';

-- Pata aliases: "pork leg" and "hock" are the most common English terms
UPDATE food_exchanges SET aliases = ARRAY['pata','pork leg','hock','knuckle','pork knuckle']
  WHERE item_name = 'Pork, Pata (Leg)';

UPDATE food_exchanges SET aliases = ARRAY['kasim','pork shoulder','pork kasim','picnic shoulder']
  WHERE item_name = 'Pork, Kasim (Picnic)';

UPDATE food_exchanges SET aliases = ARRAY['liempo','pork belly','belly']
  WHERE item_name = 'Pork, Liempo, malaman (Belly, less fat)';

UPDATE food_exchanges SET aliases = ARRAY['ham','pigi','pork ham']
  WHERE item_name = 'Pork, Pigi (Ham)';

UPDATE food_exchanges SET aliases = ARRAY['spare rib','spare ribs','tadyang','pork ribs','ribs']
  WHERE item_name = 'Pork, Tadyang (Spare rib)';

-- ── CHICKEN ──────────────────────────────────────────────────────────────────

UPDATE food_exchanges SET aliases = ARRAY['breast','chicken breast','pitso','white meat']
  WHERE item_name = 'Chicken, Pitso (Breast)';

UPDATE food_exchanges SET aliases = ARRAY['binti','drumstick','chicken leg','leg quarter']
  WHERE item_name = 'Chicken, Binti (Leg/drumstick)';

UPDATE food_exchanges SET aliases = ARRAY['thigh','hita','chicken thigh']
  WHERE item_name = 'Chicken, Hita (Thigh)';

UPDATE food_exchanges SET aliases = ARRAY['pakpak','wing','chicken wing','wings']
  WHERE item_name = 'Chicken, Pakpak (Wing)';
