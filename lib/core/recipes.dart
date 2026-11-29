/// Original air-fryer recipes written for this app (no copied content).
/// Times and temperatures follow standard air-fryer practice
/// (preheated basket-style fryer, single layer, shake/flip halfway).
/// Always cook meat to safe internal temperatures.
class Recipe {
  const Recipe(this.id, this.name, this.cat, this.minutes, this.tempF,
      this.servings, this.ingredients, this.steps);
  final String id;
  final String name;
  final String cat;
  final int minutes;
  final int tempF;
  final int servings;
  final List<String> ingredients;
  final List<String> steps;
}

const categories = <String>[
  'Chicken', 'Meat', 'Fish & Seafood', 'Vegetables', 'Frozen Foods', 'Snacks', 'Desserts',
];

/// Master time/temperature chart, fresh and frozen.
class ChartRow {
  const ChartRow(this.food, this.tempF, this.minutes, this.note);
  final String food;
  final int tempF;
  final String minutes;
  final String note;
}

const masterChart = <ChartRow>[
  ChartRow('Chicken wings', 380, '22-26', 'Flip halfway; skin side up at the end'),
  ChartRow('Chicken breast', 370, '18-22', 'To 165F internal; rest 5 min'),
  ChartRow('Chicken thighs (bone-in)', 380, '22-28', 'To 175F internal'),
  ChartRow('Chicken tenders', 400, '10-12', 'Flip halfway'),
  ChartRow('Drumsticks', 380, '20-24', 'Turn once'),
  ChartRow('Steak (1 inch)', 400, '8-12', 'To preferred doneness; rest 5 min'),
  ChartRow('Pork chops', 380, '12-15', 'To 145F internal; rest 3 min'),
  ChartRow('Bacon', 350, '8-10', 'No preheat needed'),
  ChartRow('Salmon fillet', 390, '7-9', 'Skin side down; to 145F'),
  ChartRow('Shrimp', 400, '5-7', 'Single layer, flip once'),
  ChartRow('White fish fillets', 380, '8-10', 'To 145F; flakes easily'),
  ChartRow('French fries (fresh)', 380, '15-20', 'Soak and dry potatoes first'),
  ChartRow('Frozen french fries', 400, '12-18', 'Shake twice; no oil needed'),
  ChartRow('Frozen chicken nuggets', 400, '8-10', 'Shake halfway'),
  ChartRow('Frozen mozzarella sticks', 390, '6-8', 'Watch for cheese leaks'),
  ChartRow('Frozen onion rings', 400, '8-10', 'Shake once'),
  ChartRow('Frozen fish fillets (breaded)', 400, '10-12', 'Flip halfway'),
  ChartRow('Frozen spring rolls', 390, '8-10', 'Brush lightly with oil'),
  ChartRow('Frozen pizza (personal)', 370, '6-10', 'Check crust early'),
  ChartRow('Broccoli', 375, '6-9', 'Toss with oil and salt'),
  ChartRow('Brussels sprouts (halved)', 375, '10-14', 'Cut side down first'),
  ChartRow('Cauliflower florets', 390, '10-12', 'Shake once'),
  ChartRow('Asparagus', 400, '5-7', 'Thin spears need less'),
  ChartRow('Zucchini slices', 400, '6-8', 'Do not overcrowd'),
  ChartRow('Sweet potato fries', 380, '12-16', 'Cornstarch for crisp'),
  ChartRow('Baked potato', 400, '35-40', 'Pierce skin; oil and salt'),
  ChartRow('Corn on the cob', 390, '8-10', 'Turn once'),
  ChartRow('Hard-cooked eggs', 270, '15-17', 'Ice bath right after'),
  ChartRow('Grilled cheese', 370, '6-8', 'Butter outside; flip once'),
  ChartRow('Quesadilla', 370, '5-7', 'Flip once; press down'),
];

const recipes = <Recipe>[
  // ── Chicken ──
  Recipe('c1', 'Crispy Chicken Wings', 'Chicken', 24, 380, 4,
    ['2 lb chicken wings, split', '1 tbsp baking powder', '1 tsp salt', '1 tsp garlic powder', '1/2 tsp black pepper'],
    ['Pat wings completely dry.', 'Toss with baking powder, salt, garlic powder, and pepper.', 'Air fry at 380F for 12 minutes, flip, then 10-14 more until crisp.', 'Rest 3 minutes and toss in your favorite sauce.']),
  Recipe('c2', 'Juicy Chicken Breast', 'Chicken', 20, 370, 2,
    ['2 chicken breasts', '1 tbsp olive oil', '1 tsp paprika', '1/2 tsp salt', '1/2 tsp onion powder'],
    ['Pound breasts to even thickness.', 'Rub with oil and seasonings.', 'Air fry at 370F for 9 minutes, flip, then 9-11 more to 165F internal.', 'Rest 5 minutes before slicing.']),
  Recipe('c3', 'Bone-In Chicken Thighs', 'Chicken', 26, 380, 4,
    ['4 bone-in chicken thighs', '1 tbsp oil', '1 tsp salt', '1 tsp smoked paprika', '1/2 tsp cumin'],
    ['Pat thighs dry and rub with oil and spices.', 'Air fry skin side down at 380F for 12 minutes.', 'Flip and cook 10-16 more to 175F internal.', 'Rest 5 minutes.']),
  Recipe('c4', 'Chicken Tenders', 'Chicken', 11, 400, 3,
    ['1 lb chicken tenders', '1/2 cup flour', '1 egg, beaten', '1 cup panko', '1 tsp Italian seasoning'],
    ['Dredge tenders in flour, then egg, then seasoned panko.', 'Spray lightly with oil.', 'Air fry at 400F for 5 minutes, flip, then 5-6 more.', 'Serve with honey mustard.']),
  Recipe('c5', 'Garlic Parmesan Drumsticks', 'Chicken', 22, 380, 4,
    ['6 drumsticks', '2 tbsp melted butter', '3 garlic cloves, minced', '1/4 cup grated parmesan', '1 tsp salt'],
    ['Season drumsticks with salt and air fry at 380F for 20-24 minutes, turning once.', 'Toss hot drumsticks with garlic butter and parmesan.', 'Serve immediately.']),
  Recipe('c6', 'Buffalo Cauliflower Wings (chicken style sauce)', 'Chicken', 15, 390, 3,
    ['1 head cauliflower in florets', '1/2 cup flour', '1/2 cup water', '1/2 cup buffalo sauce', '1 tsp garlic powder'],
    ['Whisk flour, water, and garlic powder into a batter.', 'Coat florets and air fry at 390F for 12 minutes, shaking once.', 'Toss with buffalo sauce and air fry 3 more minutes.']),

  // ── Meat ──
  Recipe('m1', 'Air Fryer Steak', 'Meat', 10, 400, 2,
    ['2 ribeye steaks, 1 inch thick', '1 tbsp oil', '1 tsp salt', '1/2 tsp black pepper', '1 tbsp butter'],
    ['Bring steaks to room temperature and pat dry.', 'Rub with oil, salt, and pepper.', 'Air fry at 400F for 8-12 minutes, flipping once, to preferred doneness.', 'Rest 5 minutes with butter on top.']),
  Recipe('m2', 'Pork Chops', 'Meat', 13, 380, 4,
    ['4 boneless pork chops', '1 tbsp oil', '1 tsp garlic powder', '1 tsp salt', '1/2 tsp paprika'],
    ['Rub chops with oil and seasonings.', 'Air fry at 380F for 6 minutes, flip, then 6-9 more to 145F internal.', 'Rest 3 minutes.']),
  Recipe('m3', 'Crispy Bacon', 'Meat', 9, 350, 4,
    ['8 slices bacon'],
    ['Lay bacon in a single layer, no preheat needed.', 'Air fry at 350F for 8-10 minutes to desired crispness.', 'Drain on paper towels.']),
  Recipe('m4', 'Meatballs', 'Meat', 12, 380, 4,
    ['1 lb ground beef', '1/4 cup breadcrumbs', '1 egg', '2 tbsp grated parmesan', '1 tsp Italian seasoning', '1/2 tsp salt'],
    ['Mix all ingredients gently and roll 16 meatballs.', 'Air fry at 380F for 10-12 minutes, shaking once, to 160F internal.', 'Serve with marinara.']),
  Recipe('m5', 'Lamb Chops', 'Meat', 10, 400, 2,
    ['6 lamb chops', '1 tbsp olive oil', '1 tsp rosemary', '1 tsp salt', '2 garlic cloves, minced'],
    ['Rub chops with oil, garlic, rosemary, and salt; rest 15 minutes.', 'Air fry at 400F for 8-10 minutes, flipping once.', 'Rest 5 minutes.']),
  Recipe('m6', 'Sausage Links', 'Meat', 10, 380, 4,
    ['6 Italian sausage links'],
    ['Pierce each sausage once.', 'Air fry at 380F for 9-12 minutes, turning once, to 160F internal.', 'Serve in rolls with peppers.']),

  // ── Fish & Seafood ──
  Recipe('f1', 'Salmon with Lemon', 'Fish & Seafood', 8, 390, 2,
    ['2 salmon fillets', '1 tbsp olive oil', '1 lemon, sliced', '1/2 tsp salt', '1/2 tsp dill'],
    ['Rub salmon with oil, salt, and dill.', 'Air fry skin side down at 390F for 7-9 minutes to 145F.', 'Top with lemon slices and serve.']),
  Recipe('f2', 'Garlic Butter Shrimp', 'Fish & Seafood', 6, 400, 3,
    ['1 lb large shrimp, peeled', '2 tbsp melted butter', '3 garlic cloves, minced', '1/2 tsp paprika', 'Pinch of salt'],
    ['Toss shrimp with garlic butter and paprika.', 'Air fry at 400F for 5-7 minutes, flipping once.', 'Finish with lemon juice and parsley.']),
  Recipe('f3', 'Crispy Fish Fillets', 'Fish & Seafood', 10, 400, 2,
    ['2 tilapia or cod fillets', '1/2 cup flour', '1 egg, beaten', '1 cup panko', '1 tsp Old Bay or paprika'],
    ['Bread fillets: flour, egg, seasoned panko.', 'Spray with oil and air fry at 400F for 8-10 minutes, flipping once.', 'Serve with tartar sauce.']),
  Recipe('f4', 'Tuna Steaks', 'Fish & Seafood', 6, 400, 2,
    ['2 tuna steaks', '1 tbsp soy sauce', '1 tsp sesame oil', '1/2 tsp black pepper'],
    ['Marinate tuna 10 minutes in soy and sesame oil.', 'Air fry at 400F for 5-6 minutes for medium-rare centers.', 'Slice against the grain.']),
  Recipe('f5', 'Cajun Catfish', 'Fish & Seafood', 11, 400, 4,
    ['4 catfish fillets', '2 tbsp Cajun seasoning', '1 tbsp oil', '1 lemon'],
    ['Rub fillets with oil and Cajun seasoning.', 'Air fry at 400F for 9-11 minutes, flipping once, until flaky.', 'Serve with lemon wedges.']),

  // ── Vegetables ──
  Recipe('v1', 'Crispy Broccoli', 'Vegetables', 8, 375, 3,
    ['1 head broccoli in florets', '1 tbsp olive oil', '1/2 tsp salt', '1/4 tsp garlic powder', '1 tbsp grated parmesan'],
    ['Toss florets with oil and seasonings.', 'Air fry at 375F for 6-9 minutes, shaking once.', 'Sprinkle with parmesan.']),
  Recipe('v2', 'Brussels Sprouts', 'Vegetables', 12, 375, 4,
    ['1 lb Brussels sprouts, halved', '1 tbsp oil', '1/2 tsp salt', '1 tbsp balsamic glaze'],
    ['Toss sprouts with oil and salt.', 'Air fry cut side down at 375F for 10-14 minutes.', 'Drizzle with balsamic glaze.']),
  Recipe('v3', 'Sweet Potato Fries', 'Vegetables', 14, 380, 3,
    ['2 sweet potatoes in sticks', '1 tbsp cornstarch', '1 tbsp oil', '1/2 tsp salt', '1/4 tsp paprika'],
    ['Toss sticks with cornstarch, then oil and seasonings.', 'Air fry at 380F for 12-16 minutes, shaking twice.', 'Serve immediately for best crisp.']),
  Recipe('v4', 'Baked Potatoes', 'Vegetables', 38, 400, 4,
    ['4 russet potatoes', '1 tbsp oil', '1 tsp salt'],
    ['Pierce potatoes, rub with oil and salt.', 'Air fry at 400F for 35-40 minutes until a knife slides in easily.', 'Split, fluff, and add toppings.']),
  Recipe('v5', 'Zucchini Chips', 'Vegetables', 8, 400, 2,
    ['2 zucchini in 1/4 inch rounds', '1 tbsp oil', '1/4 cup grated parmesan', '1/4 tsp salt'],
    ['Toss rounds with oil, parmesan, and salt.', 'Air fry in a single layer at 400F for 6-8 minutes.', 'Eat right away; they soften as they sit.']),
  Recipe('v6', 'Corn on the Cob', 'Vegetables', 9, 390, 4,
    ['4 ears corn, husked', '2 tbsp butter', '1/2 tsp salt', '1/4 tsp chili powder'],
    ['Rub corn with butter, salt, and chili powder.', 'Air fry at 390F for 8-10 minutes, turning once.', 'Add more butter to serve.']),

  // ── Frozen Foods ──
  Recipe('z1', 'Frozen French Fries', 'Frozen Foods', 15, 400, 3,
    ['1 lb frozen french fries', 'Salt to taste'],
    ['No thawing or oil needed.', 'Air fry at 400F for 12-18 minutes, shaking twice.', 'Salt while hot.']),
  Recipe('z2', 'Frozen Chicken Nuggets', 'Frozen Foods', 9, 400, 3,
    ['1 lb frozen chicken nuggets'],
    ['Arrange in a single layer.', 'Air fry at 400F for 8-10 minutes, shaking once.', 'Serve with dipping sauces.']),
  Recipe('z3', 'Frozen Mozzarella Sticks', 'Frozen Foods', 7, 390, 3,
    ['8 frozen mozzarella sticks'],
    ['Air fry at 390F for 6-8 minutes until cheese just starts to ooze.', 'Rest 1 minute; the filling is very hot.', 'Serve with marinara.']),
  Recipe('z4', 'Frozen Onion Rings', 'Frozen Foods', 9, 400, 3,
    ['10 oz frozen onion rings'],
    ['Air fry at 400F for 8-10 minutes, shaking once.', 'Salt lightly and serve.']),
  Recipe('z5', 'Frozen Spring Rolls', 'Frozen Foods', 9, 390, 2,
    ['6 frozen spring rolls', '1 tsp oil'],
    ['Brush rolls lightly with oil.', 'Air fry at 390F for 8-10 minutes, turning once.', 'Serve with sweet chili sauce.']),
  Recipe('z6', 'Frozen Personal Pizza', 'Frozen Foods', 8, 370, 1,
    ['1 frozen personal pizza'],
    ['Air fry at 370F for 6-10 minutes until the crust crisps and cheese bubbles.', 'Check at 6 minutes; fryers vary.', 'Rest 2 minutes before slicing.']),

  // ── Snacks ──
  Recipe('s1', 'Grilled Cheese', 'Snacks', 7, 370, 1,
    ['2 slices bread', '2 slices cheddar', '1 tbsp butter, softened'],
    ['Butter the outside of both slices and add cheese.', 'Air fry at 370F for 3-4 minutes per side.', 'Rest 1 minute before cutting.']),
  Recipe('s2', 'Quesadilla', 'Snacks', 6, 370, 1,
    ['2 flour tortillas', '1/2 cup shredded cheese', '2 tbsp cooked chicken or beans', 'Salsa to serve'],
    ['Fill and fold the tortilla.', 'Air fry at 370F for 5-7 minutes, flipping once and pressing down.', 'Cut into wedges.']),
  Recipe('s3', 'Hard-Cooked Eggs', 'Snacks', 16, 270, 6,
    ['6 eggs'],
    ['Place eggs in the basket, no water needed.', 'Air fry at 270F for 15-17 minutes.', 'Ice bath 5 minutes, then peel.']),
  Recipe('s4', 'Kale Chips', 'Snacks', 6, 350, 2,
    ['1 bunch kale, torn', '1 tsp oil', '1/4 tsp salt'],
    ['Massage kale with oil and salt.', 'Air fry at 350F for 5-6 minutes, watching closely near the end.', 'Eat immediately.']),
  Recipe('s5', 'Chickpea Snack', 'Snacks', 15, 390, 3,
    ['1 can chickpeas, drained and dried', '1 tbsp oil', '1 tsp smoked paprika', '1/2 tsp salt'],
    ['Toss chickpeas with oil and spices.', 'Air fry at 390F for 12-15 minutes, shaking twice, until crisp.', 'Cool 5 minutes; they crisp further.']),
  Recipe('s6', 'Jalapeno Poppers', 'Snacks', 10, 380, 4,
    ['6 jalapenos, halved and seeded', '4 oz cream cheese', '1/4 cup shredded cheddar', '6 bacon slices, halved'],
    ['Fill jalapeno halves with cream cheese and cheddar.', 'Wrap each with half a bacon slice.', 'Air fry at 380F for 9-10 minutes until bacon crisps.']),

  // ── Desserts ──
  Recipe('d1', 'Cinnamon Sugar Donuts', 'Desserts', 6, 350, 4,
    ['1 can biscuit dough', '3 tbsp melted butter', '1/3 cup sugar', '1 tsp cinnamon'],
    ['Cut holes in biscuit centers.', 'Air fry at 350F for 5-6 minutes until golden.', 'Brush with butter and roll in cinnamon sugar.']),
  Recipe('d2', 'Apple Chips', 'Desserts', 15, 300, 2,
    ['2 apples, thinly sliced', '1/2 tsp cinnamon'],
    ['Lay slices in a single layer; dust with cinnamon.', 'Air fry at 300F for 12-15 minutes, flipping every 4 minutes.', 'Cool completely; they crisp as they cool.']),
  Recipe('d3', 'S\'mores', 'Desserts', 4, 370, 2,
    ['4 graham crackers', '2 marshmallows', '2 chocolate squares'],
    ['Build s\'mores open-faced in the basket.', 'Air fry at 370F for 3-4 minutes until marshmallows toast.', 'Top with the second cracker.']),
  Recipe('d4', 'Banana Bread Mug Cake', 'Desserts', 12, 320, 1,
    ['1 ripe banana, mashed', '3 tbsp flour', '1 tbsp sugar', '1/4 tsp baking powder', 'Pinch of salt'],
    ['Mix all ingredients in an oven-safe ramekin.', 'Air fry at 320F for 10-12 minutes until a toothpick comes out clean.', 'Cool 5 minutes.']),
  Recipe('d5', 'Churro Bites', 'Desserts', 8, 370, 3,
    ['1 can crescent dough', '3 tbsp butter', '1/3 cup sugar', '1 tsp cinnamon'],
    ['Cut dough into bite-size pieces.', 'Air fry at 370F for 7-8 minutes until puffed and golden.', 'Toss in melted butter, then cinnamon sugar.']),
];
