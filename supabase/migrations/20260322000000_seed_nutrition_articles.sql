-- Seed data: Curated Filipino nutrition education articles
-- Sources: FNRI-DOST, NNC Philippines, DOH Philippines, FDA Philippines
-- These are summarized from publicly available official Filipino nutrition publications.

INSERT INTO public.nutrition_articles
    (title, description, content, category, content_type, source, source_url, read_time, tags)
VALUES

-- ─── GENERAL NUTRITION ───────────────────────────────────────────────────────

(
    'Pinggang Pinoy: The Filipino Healthy Food Plate',
    'The official Filipino food guide developed by FNRI-DOST showing how to portion a balanced meal for everyday Filipinos.',
    'Pinggang Pinoy is the food guide introduced by the Food and Nutrition Research Institute of the Department of Science and Technology (FNRI-DOST) to help Filipinos achieve a balanced diet. It uses a plate visual divided into three sections: one-half for rice or corn (go foods), one-quarter for fish, poultry, meat, or beans (grow foods), and one-quarter for vegetables (glow foods). A glass of water or milk accompanies every meal.

The guide emphasizes eating a variety of foods from all food groups, limiting salty, sweet, and fatty foods, and drinking plenty of water instead of sugary beverages. It replaces the old food pyramid and is designed to match Filipino eating habits and locally available foods.

Key messages:
- Half your plate should be carbohydrate staples such as rice, corn, or root crops.
- Eat at least 3 servings of vegetables daily.
- Choose fish over high-fat meats whenever possible.
- Limit processed and fast food.
- Drink 8 glasses of water per day.

Pinggang Pinoy is aligned with the Philippine Dietary Reference Intakes (PDRI) 2015 and serves as the basis for nutrition education in Philippine schools and health centers.',
    'General Nutrition', 'article', 'FNRI-DOST',
    'https://www.fnri.dost.gov.ph/index.php/tools-and-standard/pinggang-pinoy',
    '5 min read', ARRAY['pinggang pinoy', 'food guide', 'balanced diet', 'Filipino']
),

(
    'Understanding the Philippine Dietary Reference Intakes (PDRI) 2015',
    'A guide to the recommended nutrient intakes for Filipinos across different life stages, established by FNRI-DOST.',
    'The Philippine Dietary Reference Intakes (PDRI) 2015 is the scientific basis for nutrition recommendations in the Philippines. It was developed by the Food and Nutrition Research Institute (FNRI-DOST) and provides reference values for energy, protein, carbohydrates, fats, vitamins, and minerals tailored to Filipinos at different life stages and activity levels.

Key reference values for a typical Filipino adult (19–29 years, moderate activity):
- Energy: 2,000 kcal/day (female), 2,400 kcal/day (male)
- Protein: 52 g/day (female), 64 g/day (male)
- Carbohydrates: 55–75% of total energy
- Total fat: 20–30% of total energy
- Dietary fiber: 20–25 g/day

The PDRI also includes:
- Estimated Average Requirement (EAR): the intake meeting the needs of half the healthy population
- Recommended Energy/Nutrient Intake (RENI): meets the needs of nearly all healthy individuals
- Tolerable Upper Intake Level (UL): maximum intake unlikely to cause harm

These values guide meal planning, food fortification policies, and clinical nutrition practice in the Philippines.',
    'General Nutrition', 'article', 'FNRI-DOST',
    'https://www.fnri.dost.gov.ph/index.php/tools-and-standard/philippine-dietary-reference-intakes',
    '6 min read', ARRAY['PDRI', 'nutrient intake', 'reference values', 'Filipino nutrition standards']
),

(
    'How to Read Nutrition Facts Labels: A Guide for Filipinos',
    'Learn how to interpret nutrition labels on packaged food based on FDA Philippines regulations and daily value references.',
    'Reading nutrition labels helps you make informed food choices. In the Philippines, the Food and Drug Administration (FDA) requires all processed food products to display a Nutrition Facts panel.

What to look for on a Philippine nutrition label:
1. Serving size — All values listed are per serving, not per whole package. Check how many servings are in the container.
2. Energy (kcal) — Compare this against your daily energy needs (around 2,000 kcal for most adults).
3. Total fat — Includes saturated fat and trans fat. Limit saturated fat to less than 10% of daily energy (about 22 g/day).
4. Sodium — The daily limit is 2,000 mg (about 1 teaspoon of salt). High-sodium foods exceed 600 mg per serving.
5. Total carbohydrates — Includes sugars and dietary fiber. Added sugars should be kept below 10% of daily energy.
6. Protein — Important for muscle maintenance and growth.
7. % Daily Value (%DV) — Values are based on a 2,000 kcal diet. 5% or less is low; 20% or more is high.

Practical tips:
- Compare products of the same type by looking at per-100g values.
- Avoid products where sodium or saturated fat is listed first in ingredients.
- "Reduced sodium" means 25% less sodium than the original product, not necessarily low sodium.',
    'General Nutrition', 'article', 'FDA Philippines',
    'https://www.fda.gov.ph/food/food-labeling/',
    '5 min read', ARRAY['nutrition label', 'food labeling', 'FDA Philippines', 'packaged food']
),

(
    'The Filipino Food Exchange List: Practical Meal Planning',
    'An overview of the Food Exchange List developed by FNRI for planning balanced Filipino meals by food groups.',
    'The Food Exchange List (FEL) is a meal planning tool developed by the Food and Nutrition Research Institute (FNRI-DOST). It groups foods with similar nutritional content so that one food can be "exchanged" for another within the same group while keeping calorie and macronutrient intake consistent.

The six food exchange groups are:
1. Rice and Alternatives (Go foods) — rice, bread, root crops, corn; 1 exchange ≈ 80 kcal, 15 g carbs
2. Vegetables (Glow foods) — 1 exchange = 1 cup raw or ½ cup cooked leafy vegetables; ≈ 25 kcal
3. Fruits (Glow foods) — 1 exchange ≈ 60 kcal, 15 g carbs; e.g., 1 medium banana
4. Milk and Dairy — 1 exchange ≈ 80–150 kcal depending on fat content
5. Meat and Meat Alternatives (Grow foods) — 1 exchange ≈ 55–100 kcal, 7 g protein
6. Fat — 1 exchange = 1 tsp cooking oil or margarine; ≈ 45 kcal, 5 g fat

Using the FEL, a Registered Nutritionist-Dietitian (RND) can prescribe a specific number of exchanges per food group to meet a patient''s calorie and macronutrient targets. This is widely used in clinical nutrition therapy for diabetes, hypertension, and weight management in the Philippines.',
    'General Nutrition', 'article', 'FNRI-DOST',
    'https://www.fnri.dost.gov.ph/index.php/tools-and-standard/food-exchange-list',
    '6 min read', ARRAY['food exchange list', 'FEL', 'meal planning', 'food groups', 'FNRI']
),

-- ─── DIABETES ────────────────────────────────────────────────────────────────

(
    'Diabetes and the Filipino Diet: Managing Blood Sugar Through Food',
    'Practical dietary guidance for Filipinos with type 2 diabetes, focusing on carbohydrate management and Filipino staple foods.',
    'Type 2 diabetes is one of the leading causes of illness and death in the Philippines. According to the 2019 National Nutrition Survey, about 7% of Filipino adults have diabetes. Diet is the cornerstone of blood sugar management.

Key dietary principles for Filipinos with diabetes:

1. Carbohydrate counting and food exchanges
The amount and type of carbohydrates you eat directly affects blood sugar. Use the Food Exchange List to count carbohydrate servings per meal. Most adults with diabetes are advised to eat 3–4 rice exchanges per meal (45–60 g carbs).

2. Choose lower glycemic index (GI) staples
- Lower GI: brown rice, parboiled rice, sweet potato, oatmeal, legumes
- Higher GI: white rice, white bread, glutinous rice (malagkit)
Switching from white rice to brown rice or mixing half-and-half can help reduce post-meal blood sugar spikes.

3. Distribute meals evenly
Eat 3 regular meals at consistent times. Skipping meals can lead to overeating and erratic blood glucose levels. Small healthy snacks between meals may be advised by your RND.

4. Limit sugary foods and beverages
Avoid softdrinks, juice drinks, sweetened coffee, and kakanin (rice-based sweets). Opt for water, unsweetened tea, or black coffee.

5. Increase vegetable intake
Non-starchy vegetables (pechay, kangkong, sitaw, ampalaya) have minimal impact on blood sugar and provide fiber that slows glucose absorption.

6. Be cautious with fruit
Fruits contain natural sugars. Stick to 1–2 servings per meal. Avoid fruit juices; eat whole fruit instead.

Always work with a Registered Nutritionist-Dietitian for a personalized meal plan.',
    'Diabetes', 'article', 'NNC Philippines',
    'https://www.nnc.gov.ph/featured-articles',
    '7 min read', ARRAY['diabetes', 'blood sugar', 'carbohydrates', 'glycemic index', 'Filipino diet']
),

(
    'Glycemic Index of Common Filipino Foods',
    'A reference guide to the glycemic index of Filipino staple foods, fruits, and snacks to help manage blood sugar.',
    'The Glycemic Index (GI) measures how quickly a carbohydrate-containing food raises blood sugar compared to pure glucose (GI = 100). Foods with a high GI cause rapid blood sugar spikes, while low-GI foods produce a slower, more gradual rise.

GI categories:
- Low GI: 55 or below
- Medium GI: 56–69
- High GI: 70 or above

Common Filipino foods and their approximate GI:

Staples:
- White rice (steamed): GI ≈ 72 (High)
- Brown rice: GI ≈ 50 (Low)
- Sinangag (fried rice): GI ≈ 56 (Medium)
- Pandesal: GI ≈ 75 (High)
- Kamote (sweet potato, boiled): GI ≈ 44 (Low)
- Saging na saba (cooked): GI ≈ 65 (Medium)
- Corn (boiled): GI ≈ 52 (Low)

Fruits:
- Carabao mango (ripe): GI ≈ 60 (Medium)
- Banana (ripe lakatan): GI ≈ 62 (Medium)
- Papaya: GI ≈ 59 (Medium)
- Watermelon: GI ≈ 72 (High)
- Guava: GI ≈ 31 (Low)

Legumes (excellent low-GI options):
- Monggo (mung beans, boiled): GI ≈ 31 (Low)
- Tokwa (tofu): GI ≈ 15 (Low)

Tips for lowering the glycemic effect of meals:
- Cook rice ahead and refrigerate it — reheated rice has a lower GI due to resistant starch formation.
- Add ampalaya or vinegar to meals — these can reduce post-meal blood sugar response.
- Eat vegetables and protein before rice during a meal.',
    'Diabetes', 'article', 'FNRI-DOST',
    'https://www.fnri.dost.gov.ph/index.php/publications/writers-pool-corner/57-food-and-nutrition',
    '5 min read', ARRAY['glycemic index', 'blood sugar', 'rice', 'diabetes', 'Filipino foods']
),

(
    'Ampalaya and Other Filipino Foods That Help Lower Blood Sugar',
    'Scientific evidence behind traditional Filipino vegetables and herbs used in managing blood glucose levels.',
    'Several traditional Filipino foods have been studied for their potential to help manage blood sugar levels. While they are not replacements for prescribed medications, they can be valuable additions to a diabetic diet.

1. Ampalaya (Bitter Gourd / Momordica charantica)
Ampalaya is the most well-studied Filipino vegetable for diabetes management. Studies show it contains compounds (momordicin, charantin, polypeptide-P) that mimic insulin action and help lower blood glucose. The Philippine Institute of Traditional and Alternative Health Care (PITAHC) under DOH has recognized ampalaya as a medicinal plant for type 2 diabetes.
How to use: Sauté with egg and tomato (ginisang ampalaya), add to soups, or consume as juice (consult your RND first for appropriate amount).

2. Luya (Ginger)
Ginger has been shown in several studies to improve insulin sensitivity and reduce fasting blood sugar. It is commonly used in Filipino cooking (tinola, salabat).

3. Sibuyas (Onion)
Onions contain quercetin and allyl propyl disulfide, which may have glucose-lowering effects. They are a staple of Filipino sautéed dishes.

4. Monggo (Mung beans)
Monggo is low-GI and high in fiber and protein, making it an excellent carbohydrate substitute. Regular consumption of legumes is associated with better blood sugar control.

5. Malunggay (Moringa)
Malunggay leaves contain isothiocyanates that may help lower blood sugar. It is commonly added to tinola and other soups.

Important: Always inform your doctor and RND about any herbal or food remedies you are using, as they may interact with medications.',
    'Diabetes', 'article', 'NNC Philippines',
    'https://www.nnc.gov.ph/featured-articles',
    '6 min read', ARRAY['ampalaya', 'bitter gourd', 'malunggay', 'diabetes', 'Filipino medicinal foods']
),

-- ─── HYPERTENSION ────────────────────────────────────────────────────────────

(
    'Lowering Salt in Filipino Cooking: A Practical Guide for Hypertension',
    'How to reduce sodium in traditional Filipino dishes without sacrificing flavor, for patients with high blood pressure.',
    'Hypertension (high blood pressure) affects nearly 28% of Filipino adults according to the 2019 National Nutrition Survey. Excessive sodium intake is a major driver of hypertension. The World Health Organization recommends less than 2,000 mg of sodium per day (about 1 teaspoon of salt), but the average Filipino consumes significantly more.

Major sources of sodium in the Filipino diet:
- Patis (fish sauce): 1 tbsp ≈ 1,380 mg sodium
- Toyo (soy sauce): 1 tbsp ≈ 900 mg sodium
- Rock salt: 1 tsp ≈ 2,300 mg sodium
- Bagoong (shrimp paste): 1 tbsp ≈ 1,000 mg sodium
- Instant noodles: 1 pack ≈ 1,500–2,000 mg sodium
- Processed meats (tocino, longganisa, ham): 1 serving ≈ 500–800 mg sodium

Practical sodium-reduction strategies for Filipino cooking:
1. Use calamansi, sukang paombong (cane vinegar), or kamatis (tomato) to add flavor instead of salt.
2. Replace patis and toyo with reduced-sodium versions (now available in most supermarkets).
3. Use spices and herbs: garlic, luya (ginger), tanglad (lemongrass), dahon ng laurel (bay leaf), and siling labuyo.
4. Reduce the amount of condiments added at the table.
5. Limit instant noodles and processed meats to once a week or less.
6. Rinse canned goods (sardines, tuna, beans) with water to reduce sodium by up to 40%.
7. Cook sinigang and other soups without the sinigang mix — use real sampalok (tamarind) instead.',
    'Hypertension', 'article', 'NNC Philippines',
    'https://www.nnc.gov.ph/featured-articles',
    '6 min read', ARRAY['hypertension', 'sodium', 'salt reduction', 'blood pressure', 'Filipino cooking']
),

(
    'The DASH Diet Adapted for Filipinos',
    'How to follow the Dietary Approaches to Stop Hypertension (DASH) diet using locally available Filipino foods.',
    'The DASH (Dietary Approaches to Stop Hypertension) diet is clinically proven to lower blood pressure. It emphasizes fruits, vegetables, whole grains, low-fat dairy, and lean protein while limiting sodium, saturated fat, and added sugar. This guide adapts DASH principles using Filipino foods.

DASH dietary targets (per day):
- Sodium: less than 2,300 mg (ideally 1,500 mg for most hypertensive patients)
- Potassium: 4,700 mg
- Calcium: 1,250 mg
- Magnesium: 500 mg

Filipino DASH food choices:

Fruits and vegetables (8–10 servings/day):
- Potassium-rich: saging (banana), papaya, kamote, avocado, kangkong, pechay, tomato
- Aim for at least 1 cup of dark leafy greens daily

Whole grains (6–8 servings/day):
- Brown rice, whole wheat pandesal, oatmeal, corn

Lean protein (≤6 oz/day):
- Fish: bangus, tilapia, galunggong, sardines (rinse canned sardines)
- Legumes: monggo, white beans, lentils
- Tofu and tokwa
- Skinless chicken

Low-fat dairy (2–3 servings/day):
- Low-fat evaporated milk, plain yogurt, reduced-fat cheese

Foods to limit:
- Processed meats (tocino, longganisa, hotdog)
- Fried foods and coconut cream (gata)-heavy dishes
- Instant seasoning mixes (Magic Sarap, Knorr cubes)
- Salty snacks and crackers',
    'Hypertension', 'article', 'FNRI-DOST',
    'https://www.fnri.dost.gov.ph/index.php/publications/writers-pool-corner/57-food-and-nutrition',
    '7 min read', ARRAY['DASH diet', 'hypertension', 'blood pressure', 'potassium', 'Filipino foods']
),

-- ─── WEIGHT MANAGEMENT ───────────────────────────────────────────────────────

(
    'Healthy Weight Management for Filipinos: Beyond "Pag-iingat sa Pagkain"',
    'Evidence-based strategies for achieving and maintaining a healthy weight using Filipino foods and lifestyle habits.',
    'Overweight and obesity are growing concerns in the Philippines. The 2019 National Nutrition Survey found that 37.2% of Filipino adults are overweight or obese. Sustainable weight management requires changes in both diet and physical activity — not crash diets.

Understanding energy balance:
Weight is managed through the balance between energy intake (food and beverages) and energy expenditure (metabolism and physical activity). A deficit of about 500 kcal per day leads to approximately 0.5 kg of weight loss per week — a safe and sustainable rate.

Filipino dietary strategies for weight management:

1. Control rice portions
Rice is the primary carbohydrate source for Filipinos and contributes significantly to calorie intake. Use the Pinggang Pinoy model: fill only one-quarter of your plate with rice, not half.

2. Fill up on vegetables
Non-starchy vegetables are low in calories but high in fiber and volume. Start each meal with a vegetable soup or salad to reduce overall food intake.

3. Eat protein at every meal
Protein increases satiety and helps preserve muscle mass during weight loss. Good choices: eggs, tofu, fish, chicken breast, monggo.

4. Reduce sugary beverages
Softdrinks, juice drinks, and sweetened coffee are major sources of "empty calories." Replacing 2 glasses of softdrinks per day with water can cut 300–400 kcal daily.

5. Mindful eating (Maging maingat sa pagkain)
Eat slowly, chew thoroughly, avoid distractions during meals. It takes 20 minutes for the brain to register fullness.

6. Physical activity
The DOH recommends at least 150 minutes of moderate-intensity activity per week (e.g., brisk walking, cycling, dancing). Even small increases in daily movement (taking the stairs, walking to the sari-sari store) add up.',
    'Weight Management', 'article', 'NNC Philippines',
    'https://www.nnc.gov.ph/featured-articles',
    '7 min read', ARRAY['weight loss', 'obesity', 'Filipino diet', 'calorie', 'portion control']
),

(
    'Budget-Friendly Healthy Baon for Filipino Workers and Students',
    'Practical, affordable meal prep ideas for office workers and students that meet daily nutritional needs.',
    'Eating healthy on a budget is possible with the right planning. Filipino workers and students often rely on fast food or canteen meals due to convenience, but these tend to be high in sodium, fat, and calories. Preparing your own baon (packed lunch) is both healthier and more economical.

Weekly baon planning tips:

1. Cook rice in bulk
Prepare 3–4 cups of rice at the start of the week. Store in the refrigerator. Reheated rice also has slightly lower glycemic index due to resistant starch formation.

2. Batch cook ulam (viands)
Cook large portions of affordable, nutritious dishes:
- Ginisang monggo (budget: ₱30–50 per serving) — high protein, high fiber
- Sardines with tomato and onion — affordable omega-3 source
- Adobong manok (chicken adobo) — keeps well without refrigeration for several hours
- Tofu steak or tokwa''t baboy

3. Pack vegetables every day
Add a side of blanched pechay, steamed sitaw, or a simple ensaladang kamatis to every packed meal.

4. Smart snacks
- Banana (₱5–8) — filling and potassium-rich
- Boiled kamote (₱10–15) — low-GI, fiber-rich
- Hard-boiled eggs (₱8–12) — portable protein
- Roasted peanuts (₱10–15 per small pack) — healthy fats and protein

5. Hydration
Bring a tumbler of water to avoid buying sugary beverages. Add calamansi slices for flavor.

Estimated cost of a healthy packed lunch: ₱60–90 per day, compared to ₱150–250 for fast food.',
    'Weight Management', 'article', 'NNC Philippines',
    'https://www.nnc.gov.ph/featured-articles',
    '5 min read', ARRAY['meal prep', 'baon', 'budget meal', 'Filipino', 'weight management']
),

-- ─── MATERNAL & CHILD ────────────────────────────────────────────────────────

(
    'Nutrition During Pregnancy: A Guide for Filipino Mothers',
    'Recommended nutrient intakes, foods to eat and avoid, and common deficiencies during pregnancy based on Philippine guidelines.',
    'Adequate nutrition during pregnancy is critical for the health of both the mother and the developing baby. The PDRI 2015 provides specific nutrient recommendations for pregnant Filipino women.

Increased nutrient needs during pregnancy (above baseline):
- Energy: +300 kcal/day (2nd and 3rd trimester)
- Protein: +25 g/day above normal
- Iron: 27 mg/day (up from 18 mg/day)
- Folate: 600 mcg/day (up from 400 mcg/day)
- Calcium: 1,000 mg/day
- Iodine: 220 mcg/day

Key nutrients and Filipino food sources:

Iron (prevents anemia):
- Lean meat, chicken liver, malunggay, kangkong, monggo
- Pair with vitamin C-rich foods (calamansi, kamatis) to improve absorption
- Avoid drinking tea or coffee with meals as these reduce iron absorption

Folate (prevents neural tube defects):
- Malunggay leaves, kangkong, pechay, sitaw, liver
- Start folate supplementation before conception if possible

Calcium (supports fetal bone development):
- Low-fat milk, tofu, dilis (dried anchovies), malunggay, fortified foods

Iodine (prevents developmental delays):
- Use iodized salt in all cooking
- Eat seafood 2–3 times per week

Foods to avoid during pregnancy:
- Raw or undercooked meat, fish, and eggs
- High-mercury fish (shark, swordfish, king mackerel)
- Unpasteurized dairy
- Excess caffeine (limit to 200 mg/day or 1–2 cups of coffee)
- Alcohol

Recommended weight gain during pregnancy:
- Underweight (BMI < 18.5): 12.5–18 kg
- Normal weight (BMI 18.5–24.9): 11.5–16 kg
- Overweight/Obese: 7–11.5 kg',
    'Maternal & Child', 'article', 'FNRI-DOST',
    'https://www.fnri.dost.gov.ph/index.php/publications/writers-pool-corner/57-food-and-nutrition',
    '8 min read', ARRAY['pregnancy', 'maternal nutrition', 'iron', 'folate', 'Filipino mothers']
),

(
    'Exclusive Breastfeeding: Why It Matters for Filipino Infants',
    'The benefits of exclusive breastfeeding for the first 6 months, nutritional support for breastfeeding mothers, and common challenges.',
    'The World Health Organization and the Philippine Department of Health recommend exclusive breastfeeding for the first 6 months of life, followed by continued breastfeeding with appropriate complementary foods up to 2 years or beyond. Despite this, exclusive breastfeeding rates in the Philippines remain below target.

Why exclusive breastfeeding matters:
- Breast milk provides the perfect balance of nutrients for infants under 6 months.
- It contains antibodies (immunoglobulins) that protect against diarrhea, pneumonia, and other infections — leading causes of infant mortality in the Philippines.
- Breastfed infants have lower risk of obesity, diabetes, and allergies later in life.
- Breastfeeding helps the uterus return to normal size and reduces maternal risk of breast and ovarian cancer.

Nutritional needs of breastfeeding mothers (PDRI 2015):
- Additional +500 kcal/day above normal needs
- Protein: +25 g/day
- Calcium: 1,000 mg/day
- Iodine: 290 mcg/day (highest iodine requirement across all life stages)
- Vitamin A: +500 mcg RAE/day

Foods that support milk production (galactagogues):
- Malunggay (moringa) — widely used in the Philippines and supported by some clinical evidence
- Oatmeal, brown rice
- Adequate fluid intake (at least 2 liters of water per day)
- Garlic, luya (ginger)

Complementary feeding at 6 months:
When breast milk alone can no longer meet energy needs, introduce soft, mashed family foods. Start with lugaw (rice porridge) with malunggay, mashed kamote, or mashed banana. Gradually increase texture, frequency, and variety.',
    'Maternal & Child', 'article', 'DOH Philippines',
    'https://doh.gov.ph/maternal-and-child-nutrition',
    '7 min read', ARRAY['breastfeeding', 'infant nutrition', 'malunggay', 'complementary feeding', 'Filipino mothers']
),

(
    'Addressing Child Stunting in the Philippines: What Parents Can Do',
    'Understanding stunting, its causes, and practical nutrition strategies for Filipino parents to support optimal child growth.',
    'The Philippines has one of the highest stunting rates in Southeast Asia. The 2019 National Nutrition Survey reported that 26.4% of children under 5 years are stunted (height-for-age below -2 SD from the WHO median) — equivalent to about 3.3 million Filipino children. Stunting represents chronic malnutrition and has lifelong consequences on physical and cognitive development.

Causes of stunting in Filipino children:
- Inadequate dietary diversity — many Filipino children eat mostly rice with minimal protein, vegetables, and dairy
- Frequent infections (diarrhea, respiratory infections) that impair nutrient absorption
- Food insecurity and poverty
- Poor hygiene and sanitation
- Low birth weight from maternal malnutrition

Critical window of opportunity: The First 1,000 Days
The period from conception to the child''s second birthday (approximately 1,000 days) is when nutrition has the greatest impact on brain development, growth, and long-term health. Interventions during this window have the most benefit.

Nutrition strategies for Filipino parents:

Birth to 6 months: Exclusive breastfeeding
6 to 24 months: Complementary feeding
- Introduce iron-rich foods early: mashed liver, egg yolk, monggo, fortified infant cereals
- Offer a variety of vegetables and fruits daily
- Feed 3 meals + 2 snacks per day by 12 months
- Use iodized salt in all family cooking

Key nutrients to prioritize:
- Iron: prevents anemia which impairs brain development
- Zinc: supports immune function and growth (found in meat, shellfish, legumes)
- Vitamin A: eye health and immunity (malunggay, eggs, orange and yellow vegetables)
- Iodine: critical for brain development (iodized salt, seafood)

The NNC Philippines implements Operation Timbang Plus (OPT+) annually to monitor child growth in all barangays.',
    'Maternal & Child', 'article', 'NNC Philippines',
    'https://www.nnc.gov.ph/featured-articles',
    '8 min read', ARRAY['stunting', 'child nutrition', 'first 1000 days', 'malnutrition', 'Filipino children']
),

-- ─── VITAMINS & MINERALS ─────────────────────────────────────────────────────

(
    'Iron Deficiency Anemia: A Common but Preventable Problem in the Philippines',
    'Causes, symptoms, and dietary strategies to prevent and address iron deficiency anemia using Filipino foods.',
    'Iron deficiency anemia is the most common nutritional deficiency in the Philippines. The 2019 National Nutrition Survey found that 15.3% of children 6–59 months and 14.5% of women of reproductive age are anemic. Iron is essential for hemoglobin production, oxygen transport, immune function, and cognitive development.

Symptoms of iron deficiency anemia:
- Pale skin, pale inner eyelids and gums
- Fatigue and weakness
- Shortness of breath with mild exertion
- Poor concentration and memory
- Frequent headaches
- Cold hands and feet
- In children: delayed development, poor school performance

Iron-rich Filipino foods:

Heme iron (highly absorbable, from animal sources):
- Liver (atay ng manok or baboy): highest iron content — 1 serving (85g) ≈ 5–10 mg iron
- Lean beef and pork
- Clams (halaan), oysters (talaba) — excellent iron sources
- Sardines and other canned fish

Non-heme iron (plant-based, less absorbable):
- Malunggay leaves: 1 cup cooked ≈ 3 mg iron
- Kangkong (water spinach)
- Monggo (mung beans): 1 cup cooked ≈ 2.8 mg iron
- Soy products (tofu, tokwa)

Tips to maximize iron absorption:
- Eat vitamin C-rich foods with every iron-rich meal: calamansi juice, tomatoes, green pepper, guava
- Avoid drinking tea, coffee, or milk within 1 hour of iron-rich meals — they contain compounds that inhibit iron absorption
- Cooking in cast iron pots can increase the iron content of food

Prevention programs: The DOH distributes iron supplementation through the Iron Supplementation Program for young children and pregnant women in public health centers.',
    'Vitamins & Minerals', 'article', 'FNRI-DOST',
    'https://www.fnri.dost.gov.ph/index.php/publications/writers-pool-corner/57-food-and-nutrition',
    '7 min read', ARRAY['iron', 'anemia', 'malunggay', 'kangkong', 'Filipino nutrition deficiency']
),

(
    'Iodine Deficiency and the Importance of Iodized Salt in the Philippines',
    'Why iodine is critical for thyroid health and brain development, and how Filipinos can ensure adequate intake.',
    'Iodine deficiency is a major public health concern in the Philippines. The country''s geography — mountainous inland areas with volcanic soil — results in low environmental iodine, making food-based iodine intake insufficient without supplementation or fortification.

Why iodine matters:
Iodine is essential for the production of thyroid hormones, which regulate metabolism, body temperature, and are critical for normal brain development in infants and children. Deficiency during pregnancy and early childhood can cause irreversible cognitive impairment (cretinism in severe cases).

Effects of iodine deficiency:
- Goiter (enlargement of the thyroid gland)
- Hypothyroidism (fatigue, weight gain, cold sensitivity, depression)
- Intellectual disability in infants born to iodine-deficient mothers
- Increased risk of miscarriage and stillbirth

The Philippine government''s response:
The Asin Law (Republic Act 8172) mandates iodization of all salt in the Philippines. The Universal Salt Iodization program aims to ensure all households use iodized salt.

Iodine content of common Filipino foods (approximate):
- Iodized salt: 1/4 tsp ≈ 71 mcg iodine
- Seaweed (guso, lato): 1 serving ≈ 150–2000 mcg (very high)
- Fish (bangus, tilapia): 1 serving ≈ 30–60 mcg
- Shrimp and squid: 1 serving ≈ 30–35 mcg
- Milk: 1 cup ≈ 60 mcg
- Egg: 1 large ≈ 27 mcg

PDRI 2015 recommendations:
- Adults: 150 mcg/day
- Pregnant women: 220 mcg/day
- Breastfeeding women: 290 mcg/day

Simple action: Use iodized salt in all household cooking. Check the packaging — it should say "may yodo" or "iodized."',
    'Vitamins & Minerals', 'article', 'NNC Philippines',
    'https://www.nnc.gov.ph/featured-articles',
    '6 min read', ARRAY['iodine', 'iodized salt', 'thyroid', 'goiter', 'Filipino public health']
),

(
    'Vitamin A Deficiency in Filipino Children: Prevention Through Diet',
    'The role of vitamin A in child health, Filipino food sources, and the national Vitamin A supplementation program.',
    'Vitamin A deficiency (VAD) remains a public health problem in the Philippines, particularly among young children. Vitamin A is essential for vision, immune function, skin integrity, and cell growth. Severe deficiency causes night blindness and increases risk of severe infections.

Vitamin A status in the Philippines:
The 2019 National Nutrition Survey found sub-clinical vitamin A deficiency in approximately 10% of children 6–59 months. The DOH conducts bi-annual Garantisadong Pambata (GP) campaigns giving free Vitamin A supplements to children.

Vitamin A-rich Filipino foods:

Preformed vitamin A (retinol — most absorbable, from animal sources):
- Chicken or beef liver: 1 serving (85g) ≈ 4,500–9,000 mcg RAE (far exceeds daily needs)
- Egg yolk: 1 large ≈ 80 mcg RAE
- Whole milk: 1 cup ≈ 150 mcg RAE
- Canned sardines: 1 can ≈ 50 mcg RAE

Provitamin A carotenoids (converted to vitamin A in the body):
- Malunggay (moringa) leaves: excellent source — 1 cup cooked ≈ 700+ mcg RAE
- Kalabasa (squash): 1/2 cup cooked ≈ 600 mcg RAE
- Carrots: 1 medium ≈ 500 mcg RAE
- Kamote (yellow/orange variety): 1 medium baked ≈ 900 mcg RAE
- Papaya (ripe): 1 cup ≈ 150 mcg RAE
- Kangkong, pechay, ampalaya leaves: moderate amounts

PDRI 2015 recommendations:
- Children 1–3 years: 400 mcg RAE/day
- Adults: 500–600 mcg RAE/day

Practical tip: Add malunggay leaves to soups, lugaw, or tinola regularly — it is one of the cheapest and most nutrient-dense foods available in the Philippines.',
    'Vitamins & Minerals', 'article', 'FNRI-DOST',
    'https://www.fnri.dost.gov.ph/index.php/publications/writers-pool-corner/57-food-and-nutrition',
    '6 min read', ARRAY['vitamin A', 'malunggay', 'kalabasa', 'child nutrition', 'Garantisadong Pambata']
),

(
    'Calcium and Bone Health for Filipinos',
    'Why calcium is important across all life stages, and which Filipino foods are the best sources for strong bones.',
    'Calcium is the most abundant mineral in the human body and is essential for bone and teeth formation, muscle contraction, nerve transmission, and blood clotting. Inadequate calcium intake over time leads to osteoporosis — a major cause of fractures and disability among older Filipinos.

PDRI 2015 calcium recommendations:
- Children (1–8 years): 700–1,000 mg/day
- Adolescents (9–18 years): 1,300 mg/day (highest requirement — peak bone mass building)
- Adults (19–50 years): 1,000 mg/day
- Older adults (51+ years): 1,200 mg/day
- Pregnant and breastfeeding women: 1,000 mg/day

Calcium-rich Filipino foods:

Dairy sources (most bioavailable calcium):
- Full cream milk: 1 cup (240 ml) ≈ 300 mg calcium
- Evaporated milk: 1/2 cup ≈ 350 mg calcium
- Low-fat yogurt: 1 cup ≈ 415 mg calcium
- Cheese (quickmelt): 1 slice ≈ 200 mg calcium

Non-dairy sources (important for lactose-intolerant Filipinos):
- Dilis (dried anchovies, eaten whole): 1 tbsp ≈ 200 mg calcium — excellent and affordable
- Tofu (made with calcium sulfate): 1/2 cup ≈ 250 mg calcium
- Malunggay leaves: 1 cup cooked ≈ 200 mg calcium
- Bangus (milkfish, small bones eaten): 1 serving ≈ 130 mg
- Pechay and kangkong: moderate calcium content

Factors that affect calcium absorption:
- Vitamin D is essential for calcium absorption — get 15–20 minutes of morning sunlight daily
- Excess sodium, caffeine, and alcohol increase calcium excretion in the urine
- Phytates in bran and oxalates in spinach reduce calcium absorption (but this is not a major concern with a varied Filipino diet)

Bone health is built during adolescence and maintained throughout adulthood. Encourage children and teens to drink milk daily and be physically active.',
    'Vitamins & Minerals', 'article', 'FNRI-DOST',
    'https://www.fnri.dost.gov.ph/index.php/publications/writers-pool-corner/57-food-and-nutrition',
    '6 min read', ARRAY['calcium', 'bone health', 'osteoporosis', 'dilis', 'malunggay', 'dairy']
);
