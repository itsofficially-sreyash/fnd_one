import 'package:string_similarity/string_similarity.dart';
import 'package:FoundOne/data/Model/post_model.dart';

class SmartSearchService {
  // Synonym dictionary for common items
  static const Map<String, List<String>> synonymDictionary = {
    // Existing items
    'bottle': [
      'milton',
      'flask',
      'container',
      'tumbler',
      'sipper',
      'water bottle',
      'drinking bottle',
      'thermos',
      'insulated bottle',
      'reusable bottle',
      'sports bottle',
      'gym bottle',
      'travel mug',
      'hydro flask',
      'nalgene',
      'canteen',
      'vacuum bottle',
      'steel bottle',
      'plastic bottle',
      'glass bottle',
      'collapsible bottle',
    ],
    'phone': [
      'mobile',
      'smartphone',
      'cell',
      'device',
      'iphone',
      'android',
      'samsung',
      'oneplus',
      'realme',
      'xiaomi',
      'vivo',
      'oppo',
      'google pixel',
      'nokia',
      'motorola',
      'sony',
      'huawei',
      'blackberry',
      'flip phone',
      'feature phone',
      'cellphone',
      'handset',
      'phablet',
      'gaming phone',
      'budget phone',
      'flagship phone',
    ],
    'bag': [
      'backpack',
      'purse',
      'handbag',
      'satchel',
      'tote',
      'messenger',
      'laptop bag',
      'college bag',
      'rucksack',
      'knapsack',
      'daypack',
      'drawstring bag',
      'gym bag',
      'duffel bag',
      'crossbody bag',
      'fanny pack',
      'waist bag',
      'book bag',
      'campus backpack',
      'hiking backpack',
      'travel bag',
      'shoulder bag',
      'clutch',
      'sling bag',
      'anti-theft bag',
      'leather bag',
      'canvas bag',
    ],
    'watch': [
      'timepiece',
      'smartwatch',
      'wristwatch',
      'apple watch',
      'fitbit',
      'garmin',
      'digital watch',
      'analog watch',
      'fitness tracker',
      'luxury watch',
      'casio watch',
      'rolex',
      'fossil watch',
      'timex',
      'pocket watch',
      'diving watch',
      'sports watch',
      'chronograph',
      'quartz watch',
      'mechanical watch',
      'activity tracker',
      'wearable',
    ],
    'keys': [
      'car keys',
      'house keys',
      'keychain',
      'key ring',
      'remote',
      'room keys',
      'locker keys',
      'bike keys',
      'dorm keys',
      'apartment keys',
      'office keys',
      'usb key',
      'fob',
      'key fob',
      'master key',
      'spare keys',
      'ignition key',
      'padlock key',
      'suitcase keys',
      'mailbox keys',
      'gym locker keys',
      'lab keys',
    ],
    'wallet': [
      'purse',
      'billfold',
      'card holder',
      'money clip',
      'coin purse',
      'cash holder',
      'leather wallet',
      'minimalist wallet',
      'rfid wallet',
      'bifold wallet',
      'trifold wallet',
      'chain wallet',
      'travel wallet',
      'slim wallet',
      'designer wallet',
      'crypto wallet', // physical hardware wallet for students into tech
    ],
    'glasses': [
      'spectacles',
      'eyewear',
      'sunglasses',
      'reading glasses',
      'prescription glasses',
      'safety glasses',
      'blue light glasses',
      'computer glasses',
      'transition lenses',
      'bifocals',
      'progressive glasses',
      'sports glasses',
      'goggles',
      'aviators',
      'wayfarers',
      'round glasses',
      'cat eye glasses',
      'rimless glasses',
      'clip-on sunglasses',
    ],
    'earphones': [
      'headphones',
      'earbuds',
      'airpods',
      'headset',
      'buds',
      'wireless earbuds',
      'bluetooth headphones',
      'gaming headset',
      'noise cancelling headphones',
      'over ear headphones',
      'in ear headphones',
      'wired earphones',
      'sport earbuds',
      'true wireless earbuds',
      'beats headphones',
      'sony headphones',
      'bose earbuds',
      'jabra headset',
      'podcast headphones',
      'study headphones',
    ],
    'charger': [
      'adapter',
      'power cord',
      'cable',
      'charging cable',
      'usb cable',
      'power bank',
      'portable charger',
      'phone charger',
      'laptop charger',
      'wireless charger',
      'fast charger',
      'type c charger',
      'lightning cable',
      'micro usb',
      'car charger',
      'wall charger',
      'solar charger',
      'multi port charger',
      'anker power bank',
      'travel adapter',
      'extension charger',
    ],
    'book': [
      'novel',
      'textbook',
      'notebook',
      'diary',
      'journal',
      'magazine',
      'study material',
      'reference book',
      'guidebook',
      'workbook',
      'lab manual',
      'course book',
      'ebook reader' // but physical context
          'comic book',
      'manga',
      'planner book',
      'sketchbook',
      'recipe book',
      'poetry book',
      'self help book',
      'fiction book',
      'non fiction book',
      'library book',
      'borrowed book',
    ],
    'pen': [
      'pencil',
      'marker',
      'highlighter',
      'writing instrument',
      'ballpoint',
      'gel pen',
      'fountain pen',
      'felt tip',
      'rollerball pen',
      'mechanical pencil',
      'colored pencil',
      'permanent marker',
      'whiteboard marker',
      'calligraphy pen',
      'stylo',
      'ink pen',
      'erasable pen',
      'pilot pen',
      'uni ball',
      'sharpie',
      'crayon',
    ],
    'cap': [
      'hat',
      'beanie',
      'helmet',
      'headwear',
      'baseball cap',
      'snapback',
      'bucket hat',
      'trucker hat',
      'visors',
      'fedora',
      'beret',
      'wool cap',
      'knit cap',
      'sports cap',
      'golf cap',
      'newsboy cap',
      'dad hat',
      'flat cap',
    ],
    'shoe': [
      'footwear',
      'sneakers',
      'sandals',
      'boots',
      'slippers',
      'flip flops',
      'running shoes',
      'casual shoes',
      'formal shoes',
      'loafers',
      'espadrilles',
      'crocs',
      'vans',
      'nike shoes',
      'adidas sneakers',
      'puma',
      'converse',
      'hiking boots',
      'campus shoes',
      'gym shoes',
      'dance shoes',
      'rain boots',
      'slides',
    ],
    'ring': [
      'band',
      'wedding ring',
      'engagement ring',
      'jewelry',
      'finger ring',
      'signet ring',
      'class ring',
      'promise ring',
      'mood ring',
      'stackable ring',
      'gemstone ring',
      'silver ring',
      'gold ring',
      'diamond ring',
      'key ring', // but already in keys
    ],
    'necklace': [
      'chain',
      'pendant',
      'jewelry',
      'locket',
      'choker',
      'beaded necklace',
      'pearl necklace',
      'cross necklace',
      'layered necklace',
      'statement necklace',
      'gold chain',
      'silver chain',
      'name necklace',
      'infinity necklace',
    ],

    // Study & Academic Items
    'laptop': [
      'computer',
      'notebook',
      'macbook',
      'gaming laptop',
      'chromebook',
      'ultrabook',
      'workstation',
      'dell laptop',
      'hp laptop',
      'lenovo thinkpad',
      'asus laptop',
      'surface laptop',
      '2 in 1 laptop',
      'student laptop',
      'portable computer',
      'netbook',
      'rugged laptop',
    ],
    'tablet': [
      'ipad',
      'android tablet',
      'kindle',
      'e-reader',
      'tab',
      'slate',
      'surface tablet',
      'galaxy tab',
      'fire tablet',
      'drawing tablet',
      'note taking tablet',
      'portable tablet',
      'mini tablet',
    ],
    'calculator': [
      'scientific calculator',
      'graphing calculator',
      'basic calculator',
      'casio',
      'ti calculator',
      'financial calculator',
      'engineering calculator',
      'solar calculator',
      'pocket calculator',
      'desktop calculator',
    ],
    'stapler': [
      'binding machine',
      'paper fastener',
      'office stapler',
      'electric stapler',
      'mini stapler',
      'heavy duty stapler',
      'staple gun',
    ],
    'scissors': [
      'craft scissors',
      'paper scissors',
      'cutting tool',
      'safety scissors',
      'kitchen shears',
      'fabric scissors',
      'left handed scissors',
      'pinking shears',
    ],
    'ruler': [
      'scale',
      'measuring tape',
      'straight edge',
      'geometry set',
      'protractor',
      'triangular ruler',
      'folding ruler',
      'metal ruler',
      'plastic ruler',
      'wooden ruler',
      'digital ruler',
    ],
    'eraser': [
      'rubber',
      'correction tape',
      'whitener',
      'correction fluid',
      'kneaded eraser',
      'vinyl eraser',
      'electric eraser',
      'art eraser',
    ],
    'sharpener': [
      'pencil sharpener',
      'blade sharpener',
      'electric sharpener',
      'manual sharpener',
      'pocket sharpener',
      'cosmetic sharpener',
    ],
    'highlighter': [
      'marker',
      'fluorescent pen',
      'highlighting pen',
      'pastel highlighter',
      'gel highlighter',
      'liquid highlighter',
      'dual tip highlighter',
      'stabilo highlighter',
    ],
    'sticky notes': [
      'post it',
      'memo pad',
      'reminder notes',
      'adhesive notes',
      'flags',
      'page markers',
      'colored sticky notes',
      'pop up notes',
      'index tabs',
    ],
    'binder': [
      'file',
      'folder',
      'ring binder',
      'document holder',
      '3 ring binder',
      'presentation binder',
      'portfolio binder',
      'zipper binder',
      'accordion file',
      'expandable folder',
    ],
    'flash drive': [
      'usb',
      'pen drive',
      'memory stick',
      'thumb drive',
      'usb stick',
      'external storage',
      'data stick',
      'jump drive',
      'usb flash',
      'sandisk usb',
      'encrypted usb',
      'high capacity drive',
    ],

    // Personal Care & Hygiene
    'toothbrush': [
      'electric toothbrush',
      'manual toothbrush',
      'dental brush',
      'soft bristle toothbrush',
      'travel toothbrush',
      'sonic toothbrush',
      'oral b',
      'colgate toothbrush',
      'bamboo toothbrush',
    ],
    'toothpaste': [
      'dental paste',
      'tooth gel',
      'oral care',
      'fluoride toothpaste',
      'whitening toothpaste',
      'sensitive toothpaste',
      'herbal toothpaste',
      'travel size toothpaste',
    ],
    'soap': [
      'body wash',
      'hand soap',
      'bar soap',
      'liquid soap',
      'shower gel',
      'antibacterial soap',
      'moisturizing soap',
      'face soap',
      'organic soap',
      'scented soap',
    ],
    'shampoo': [
      'hair wash',
      'cleansing shampoo',
      'anti-dandruff shampoo',
      'conditioner',
      'dry shampoo',
      'volumizing shampoo',
      'color safe shampoo',
      'travel shampoo',
      'herbal shampoo',
    ],
    'towel': [
      'bath towel',
      'hand towel',
      'face towel',
      'microfiber towel',
      'beach towel',
      'gym towel',
      'travel towel',
      'quick dry towel',
      'hair towel',
      'kitchen towel',
    ],
    'comb': [
      'hairbrush',
      'hair comb',
      'detangling brush',
      'wide tooth comb',
      'pocket comb',
      'styling comb',
      'round brush',
      'paddle brush',
      'vent brush',
    ],
    'razor': [
      'shaver',
      'electric razor',
      'disposable razor',
      'safety razor',
      'cartridge razor',
      'straight razor',
      'women razor',
      'travel razor',
      'gillette razor',
    ],
    'deodorant': [
      'antiperspirant',
      'body spray',
      'perfume',
      'fragrance',
      'roll on deodorant',
      'stick deodorant',
      'natural deodorant',
      'scented deodorant',
      'unscented deodorant',
    ],
    'face wash': [
      'facial cleanser',
      'face cleanser',
      'cleansing gel',
      'foam cleanser',
      'acne wash',
      'oil control wash',
      'exfoliating scrub',
      'micellar water',
    ],
    'moisturizer': [
      'lotion',
      'body lotion',
      'face cream',
      'skin cream',
      'hand cream',
      'night cream',
      'day cream',
      'sunscreen lotion',
      'anti aging cream',
      'hydrating gel',
    ],

    // Clothing & Apparel
    'shirt': [
      't-shirt',
      'formal shirt',
      'casual shirt',
      'polo shirt',
      'blouse',
      'top',
      'graphic tee',
      'v neck shirt',
      'button down shirt',
      'oversized shirt',
      'crop top',
      'tank top',
      'long sleeve shirt',
      'short sleeve shirt',
      'hooded shirt',
    ],
    'pants': [
      'trousers',
      'jeans',
      'chinos',
      'shorts',
      'track pants',
      'joggers',
      'cargo pants',
      'leggings',
      'yoga pants',
      'denim jeans',
      'skinny jeans',
      'straight leg pants',
      'formal trousers',
      'sweatpants',
      'capri pants',
    ],
    'jacket': [
      'hoodie',
      'sweatshirt',
      'blazer',
      'coat',
      'windbreaker',
      'cardigan',
      'denim jacket',
      'leather jacket',
      'bomber jacket',
      'puffer jacket',
      'rain jacket',
      'fleece jacket',
      'varsity jacket',
      'trench coat',
    ],
    'underwear': [
      'innerwear',
      'briefs',
      'boxers',
      'undergarments',
      'bras',
      'panties',
      'boxer briefs',
      'thongs',
      'sports bra',
      'seamless underwear',
    ],
    'socks': [
      'ankle socks',
      'crew socks',
      'sports socks',
      'formal socks',
      'no show socks',
      'knee high socks',
      'wool socks',
      'compression socks',
      'patterned socks',
      'athletic socks',
    ],
    'tie': [
      'necktie',
      'bow tie',
      'formal tie',
      'silk tie',
      'skinny tie',
      'clip on tie',
      'patterned tie',
      'cravat',
    ],

    // Electronics & Gadgets
    'mouse': [
      'computer mouse',
      'wireless mouse',
      'gaming mouse',
      'optical mouse',
      'trackball mouse',
      'ergonomic mouse',
      'bluetooth mouse',
      'laser mouse',
      'vertical mouse',
      'logitech mouse',
      'razer mouse',
    ],
    'keyboard': [
      'wireless keyboard',
      'mechanical keyboard',
      'gaming keyboard',
      'membrane keyboard',
      'ergonomic keyboard',
      'bluetooth keyboard',
      'compact keyboard',
      'tenkeyless keyboard',
      'rgb keyboard',
      'ipad keyboard',
    ],
    'speaker': [
      'bluetooth speaker',
      'portable speaker',
      'wireless speaker',
      'sound system',
      'bookshelf speaker',
      'soundbar',
      'party speaker',
      'smart speaker',
      'jbl speaker',
      'bose speaker',
      'echo speaker',
    ],
    'camera': [
      'digital camera',
      'dslr',
      'instant camera',
      'webcam',
      'action camera',
      'mirrorless camera',
      'point and shoot',
      'gopro',
      'canon camera',
      'nikon camera',
      'phone camera' // accessory
          'security camera',
      'vlogging camera',
    ],
    'hard drive': [
      'external drive',
      'hdd',
      'ssd',
      'storage device',
      'portable drive',
      'internal hard drive',
      'nas drive',
      'backup drive',
      'seagate hdd',
      'western digital',
      'flash ssd',
    ],
    'router': [
      'wifi router',
      'modem',
      'internet router',
      'wireless router',
      'mesh router',
      'gaming router',
      'dual band router',
      'tp link router',
      'netgear router',
      'modem router combo',
    ],
    'extension cord': [
      'power strip',
      'extension lead',
      'power extension',
      'multi-plug',
      'surge protector',
      'usb extension',
      'outdoor extension',
      'smart power strip',
      'travel extension',
    ],

    // Room & Living Essentials
    'pillow': [
      'cushion',
      'throw pillow',
      'bed pillow',
      'neck pillow',
      'body pillow',
      'memory foam pillow',
      'travel pillow',
      'decorative pillow',
      'orthopedic pillow',
      'cooling pillow',
    ],
    'blanket': [
      'comforter',
      'duvet',
      'bedsheet',
      'quilt',
      'throw blanket',
      'weighted blanket',
      'electric blanket',
      'fleece blanket',
      'wool blanket',
      'travel blanket',
      'picnic blanket',
    ],
    'lamp': [
      'desk lamp',
      'table lamp',
      'study lamp',
      'led lamp',
      'reading lamp',
      'floor lamp',
      'clip on lamp',
      'usb lamp',
      'touch lamp',
      'smart lamp',
      'gooseneck lamp',
    ],
    'mirror': [
      'hand mirror',
      'wall mirror',
      'compact mirror',
      'full length mirror',
      'makeup mirror',
      'lighted mirror',
      'pocket mirror',
      'standing mirror',
      'vanity mirror',
    ],
    'clock': [
      'alarm clock',
      'wall clock',
      'digital clock',
      'table clock',
      'analog clock',
      'smart clock',
      'projection clock',
      'travel alarm',
      'radio clock',
      'atomic clock',
    ],
    'fan': [
      'table fan',
      'ceiling fan',
      'pedestal fan',
      'exhaust fan',
      'tower fan',
      'usb fan',
      'clip on fan',
      'battery fan',
      'oscillating fan',
      'misting fan',
    ],
    'mat': [
      'yoga mat',
      'floor mat',
      'exercise mat',
      'door mat',
      'bath mat',
      'kitchen mat',
      'anti fatigue mat',
      'welcome mat',
      'prayer mat',
      'camping mat',
    ],
    'hanger': [
      'clothes hanger',
      'coat hanger',
      'garment hanger',
      'wooden hanger',
      'plastic hanger',
      'velvet hanger',
      'pants hanger',
      'suit hanger',
      'space saving hanger',
    ],
    'basket': [
      'laundry basket',
      'storage basket',
      'clothes basket',
      'wicker basket',
      'wire basket',
      'picnic basket',
      'fruit basket',
      'organizer basket',
      'folding basket',
    ],
    'trash can': [
      'dustbin',
      'garbage bin',
      'waste basket',
      'rubbish bin',
      'recycling bin',
      'step trash can',
      'kitchen bin',
      'office bin',
      'sensor bin',
      'compost bin',
    ],

    // Kitchen & Food Items
    'plate': [
      'dish',
      'dinner plate',
      'serving plate',
      'disposable plate',
      'ceramic plate',
      'plastic plate',
      'side plate',
      'salad plate',
      'dessert plate',
      'microwave plate',
    ],
    'cup': [
      'mug',
      'coffee cup',
      'tea cup',
      'drinking cup',
      'tumbler',
      'travel mug',
      'insulated cup',
      'disposable cup',
      'ceramic mug',
      'glass cup',
      'sippy cup',
    ],
    'spoon': [
      'teaspoon',
      'tablespoon',
      'serving spoon',
      'dessert spoon',
      'soup spoon',
      'wooden spoon',
      'plastic spoon',
      'measuring spoon',
      'stirring spoon',
    ],
    'fork': [
      'dinner fork',
      'salad fork',
      'dessert fork',
      'serving fork',
      'plastic fork',
      'cake fork',
      'seafood fork',
      'spork',
    ],
    'knife': [
      'butter knife',
      'table knife',
      'kitchen knife',
      'steak knife',
      'bread knife',
      'utility knife',
      'paring knife',
      'pocket knife',
      'swiss army knife',
    ],
    'bowl': [
      'cereal bowl',
      'soup bowl',
      'mixing bowl',
      'serving bowl',
      'salad bowl',
      'glass bowl',
      'plastic bowl',
      'ramekin',
      'noodle bowl',
      'popcorn bowl',
    ],
    'lunch box': [
      'tiffin box',
      'food container',
      'meal box',
      'bento box',
      'insulated lunch box',
      'stackable lunch box',
      'microwave lunch box',
      'kids lunch box',
      'adult lunch kit',
    ],
    'thermos': [
      'insulated flask',
      'vacuum flask',
      'coffee thermos',
      'soup thermos',
      'travel thermos',
      'steel thermos',
      'wide mouth thermos',
    ],

    // Sports & Fitness
    'ball': [
      'football',
      'basketball',
      'cricket ball',
      'tennis ball',
      'volleyball',
      'soccer ball',
      'golf ball',
      'ping pong ball',
      'baseball',
      'rugby ball',
      'dodgeball',
      'medicine ball',
    ],
    'racket': [
      'tennis racket',
      'badminton racket',
      'squash racket',
      'racquetball racket',
      'pickleball paddle',
      'table tennis paddle',
      'graphite racket',
      'aluminum racket',
    ],
    'gym bag': [
      'sports bag',
      'duffel bag',
      'workout bag',
      'athletic bag',
      'shoe compartment bag',
      'waterproof gym bag',
      'yoga bag',
      'fitness duffel',
    ],
    'water bottle': [
      'sports bottle',
      'gym bottle',
      'insulated bottle',
      'reusable water bottle',
      'filtered bottle',
      'collapsible water bottle',
      'infuser bottle',
    ],

    // Medical & Health
    'medicine': [
      'medication',
      'pills',
      'tablets',
      'prescription',
      'supplements',
      'vitamins',
      'antibiotics',
      'allergy meds',
      'cold medicine',
      'headache pills',
      'herbal supplements',
      'protein powder',
    ],
    'thermometer': [
      'digital thermometer',
      'fever thermometer',
      'forehead thermometer',
      'ear thermometer',
      'oral thermometer',
      'infrared thermometer',
      'mercury thermometer',
    ],
    'band aid': [
      'adhesive bandage',
      'plaster',
      'wound dressing',
      'fabric band aid',
      'waterproof band aid',
      'kids band aid',
      'blister plaster',
    ],
    'pain reliever': [
      'painkiller',
      'aspirin',
      'ibuprofen',
      'paracetamol',
      'acetaminophen',
      'naproxen',
      'tylenol',
      'advil',
      'muscle relaxant',
    ],

    // Stationery & Office
    'paper': [
      'notebook paper',
      'copy paper',
      'loose leaf',
      'printing paper',
      'graph paper',
      'lined paper',
      'recycled paper',
      'cardstock',
      'photo paper',
      'sketch paper',
      'construction paper',
    ],
    'glue': [
      'adhesive',
      'glue stick',
      'liquid glue',
      'craft glue',
      'super glue',
      'hot glue',
      'wood glue',
      'fabric glue',
      'school glue',
    ],
    'tape': [
      'scotch tape',
      'masking tape',
      'duct tape',
      'adhesive tape',
      'double sided tape',
      'electrical tape',
      'painters tape',
      'washi tape',
      'packaging tape',
    ],
    'clip': [
      'paper clip',
      'binder clip',
      'bulldog clip',
      'gem clip',
      'alligator clip',
      'hair clip' // but context is stationery
          'magnetic clip',
      'jumbo clip',
    ],

    // Transportation
    'bicycle': [
      'bike',
      'cycle',
      'mountain bike',
      'road bike',
      'hybrid bike',
      'electric bike',
      'folding bike',
      'bmx bike',
      'cruiser bike',
      'commuter bike',
      'campus bike',
    ],
    'helmet': [
      'bike helmet',
      'safety helmet',
      'cycling helmet',
      'motorcycle helmet',
      'skate helmet',
      'full face helmet',
      'open face helmet',
      'smart helmet',
    ],
    'lock': [
      'bike lock',
      'padlock',
      'chain lock',
      'cable lock',
      'u lock',
      'combination lock',
      'key lock',
      'smart lock',
      'door lock',
      'luggage lock',
    ],

    // Entertainment
    'game': [
      'video game',
      'board game',
      'card game',
      'mobile game',
      'console game',
      'pc game',
      'chess set',
      'monopoly',
      'uno cards',
      'puzzle game',
      'vr game',
      'party game',
    ],
    'guitar': [
      'acoustic guitar',
      'electric guitar',
      'bass guitar',
      'classical guitar',
      'ukulele',
      'travel guitar',
      'beginner guitar',
      'fender guitar',
      'gibson guitar',
    ],
    'headset': [
      'gaming headset',
      'vr headset',
      'bluetooth headset',
      'noise cancelling headset',
      'call center headset',
      'wireless headset',
      'over ear headset',
      'in ear headset',
    ],

    // Additional items focused on college students
    'umbrella': [
      'rain umbrella',
      'compact umbrella',
      'folding umbrella',
      'golf umbrella',
      'travel umbrella',
      'windproof umbrella',
      'clear umbrella',
      'automatic umbrella',
    ],
    'raincoat': [
      'rain jacket',
      'poncho',
      'waterproof coat',
      'trench raincoat',
      'packable raincoat',
      'hooded raincoat',
      'lightweight raincoat',
    ],
    'id card': [
      'student id',
      'college id',
      'identification card',
      'campus card',
      'access card',
      'library card',
      'meal card',
      'bus pass',
      'driver license',
      'passport',
      'voter id',
    ],
    'planner': [
      'agenda',
      'organizer',
      'daily planner',
      'weekly planner',
      'academic planner',
      'bullet journal',
      'study planner',
      'appointment book',
    ],
    'flashlight': [
      'torch',
      'led flashlight',
      'pocket flashlight',
      'rechargeable flashlight',
      'headlamp',
      'keychain flashlight',
      'emergency light',
    ],
    'earphone case': [
      'airpods case',
      'earbuds case',
      'charging case',
      'protective case',
      'silicone case',
      'leather case',
    ],
    'belt': [
      'waist belt',
      'leather belt',
      'fabric belt',
      'formal belt',
      'casual belt',
      'reversible belt',
      'buckle belt',
    ],
    'scarf': [
      'neck scarf',
      'wool scarf',
      'silk scarf',
      'infinity scarf',
      'fashion scarf',
      'winter scarf',
      'head scarf',
    ],
    'gloves': [
      'hand gloves',
      'winter gloves',
      'leather gloves',
      'touchscreen gloves',
      'sports gloves',
      'cycling gloves',
      'workout gloves',
    ],
    'earrings': [
      'stud earrings',
      'hoop earrings',
      'dangle earrings',
      'clip on earrings',
      'pearl earrings',
      'gold earrings',
      'silver earrings',
    ],
    'bracelet': [
      'wrist bracelet',
      'bangle',
      'charm bracelet',
      'friendship bracelet',
      'beaded bracelet',
      'leather bracelet',
      'fitness bracelet',
    ],
    'sunglasses case': [
      'eyewear case',
      'glasses case',
      'hard case',
      'soft pouch',
      'travel case',
    ],
    'power strip': [
      'surge protector',
      'multi outlet',
      'extension board',
      'usb power strip',
      'smart strip',
      'dorm power strip',
    ],
    'hdmi cable': [
      'video cable',
      'display cable',
      'tv cable',
      'high speed hdmi',
      '4k cable',
      'ethernet hdmi',
    ],
    'printer': [
      'inkjet printer',
      'laser printer',
      'wireless printer',
      'all in one printer',
      'portable printer',
      'photo printer',
      'campus printer',
    ],
    'index cards': [
      'flash cards',
      'study cards',
      'note cards',
      'ruled cards',
      'blank cards',
      'colored index cards',
    ],
    'syllabus': [
      'course outline',
      'class schedule',
      'academic plan',
      'subject syllabus',
      'printed syllabus',
    ],
    'assignment': [
      'homework',
      'project',
      'paper',
      'essay',
      'report',
      'lab report',
      'term paper',
    ],
    'skateboard': [
      'longboard',
      'cruiser board',
      'electric skateboard',
      'penny board',
      'campus skateboard',
      'trick board',
    ],
    'scooter': [
      'kick scooter',
      'electric scooter',
      'folding scooter',
      'campus scooter',
      'razor scooter',
      'mobility scooter',
    ],
    'snack': [
      'energy bar',
      'protein bar',
      'granola bar',
      'chips',
      'nuts',
      'candy',
      'chocolate',
      'fruit snack',
      'study snack',
    ],
    'coffee maker': [
      'drip coffee maker',
      'single serve',
      'french press',
      'portable coffee maker',
      'keurig',
      'dorm coffee machine',
    ],
    'mini fridge': [
      'compact fridge',
      'dorm fridge',
      'portable refrigerator',
      'beverage cooler',
      'small freezer',
    ],
    'laundry bag': [
      'hamper',
      'dirty clothes bag',
      'mesh laundry bag',
      'folding hamper',
      'travel laundry bag',
    ],
    'dorm key': [
      'room key',
      'hostel key',
      'apartment key',
      'access key',
      'electronic key',
    ],
    'textbook rental': [
      'rented book',
      'borrowed textbook',
      'library textbook',
      'used textbook',
    ],
    'lecture notes': [
      'class notes',
      'handwritten notes',
      'typed notes',
      'study notes',
      'notebook pages',
    ],
    'group project materials': [
      'poster board',
      'presentation slides printout',
      'model kit',
      'research papers',
    ],
    'campus map': [
      'college map',
      'university guide',
      'printed map',
      'brochure',
    ],
    'event ticket': [
      'concert ticket',
      'sports ticket',
      'club event pass',
      'seminar ticket',
      'party invite',
    ],
    'club membership card': [
      'society card',
      'group id',
      'extracurricular card',
      'gym membership',
    ],
  };

  // Brand-to-category mapping
  static const Map<String, List<String>> brandMapping = {
    'milton': [
      'bottle',
      'flask',
      'container',
      'thermos',
      'lunch box',
      'sipper',
      'water bottle',
      'insulated bottle',
    ],
    'apple': [
      'phone',
      'iphone',
      'watch',
      'airpods',
      'macbook',
      'ipad',
      'laptop',
      'tablet',
      'earphones',
      'charger',
      'mouse',
      'keyboard',
      'headset',
      'fitness tracker',
    ],
    'samsung': [
      'phone',
      'smartphone',
      'galaxy',
      'watch',
      'tablet',
      'laptop',
      'earphones',
      'charger',
      'speaker',
      'camera',
      'hard drive',
      'tv',
    ],
    'nike': [
      'shoe',
      'sneakers',
      'cap',
      'bag',
      'shirt',
      'jacket',
      'shorts',
      'pants',
      'socks',
      'underwear',
      'gym bag',
      'ball',
      'racket',
    ],
    'adidas': [
      'shoe',
      'sneakers',
      'cap',
      'bag',
      'shirt',
      'jacket',
      'shorts',
      'pants',
      'socks',
      'gym bag',
      'ball',
      'racket',
    ],
    'sony': [
      'headphones',
      'earphones',
      'camera',
      'speaker',
      'laptop',
      'charger',
      'hard drive',
      'router',
      'keyboard',
      'mouse',
    ],
    'jbl': ['speaker', 'headphones', 'earphones', 'headset'],
    'boat': [
      'earphones',
      'headphones',
      'speaker',
      'watch',
      'charger',
      'power bank',
    ],
    'fastrack': ['watch', 'bag', 'wallet', 'sunglasses', 'cap'],
    'titan': ['watch', 'sunglasses'],
    'parker': ['pen', 'notebook'],
    'reynolds': ['pen'],
    'hp': [
      'laptop',
      'printer',
      'charger',
      'mouse',
      'keyboard',
      'tablet',
      'hard drive',
      'monitor',
    ],
    'dell': [
      'laptop',
      'charger',
      'mouse',
      'keyboard',
      'tablet',
      'hard drive',
      'monitor',
    ],
    'lenovo': [
      'laptop',
      'charger',
      'tablet',
      'phone',
      'mouse',
      'keyboard',
      'hard drive',
    ],

    // Additional popular brands for students
    'xiaomi': [
      'phone',
      'earphones',
      'speaker',
      'laptop',
      'tablet',
      'power bank',
      'charger',
      'watch',
      'router',
      'camera',
    ],
    'realme': [
      'phone',
      'earphones',
      'speaker',
      'watch',
      'tablet',
      'charger',
      'power bank',
    ],
    'oneplus': ['phone', 'earphones', 'watch', 'tablet', 'charger'],
    'vivo': ['phone', 'earphones', 'watch'],
    'oppo': ['phone', 'earphones', 'watch'],
    'asus': [
      'laptop',
      'phone',
      'tablet',
      'router',
      'mouse',
      'keyboard',
      'monitor',
    ],
    'acer': ['laptop', 'tablet', 'monitor', 'mouse', 'keyboard'],
    'msi': ['laptop', 'gaming laptop', 'mouse', 'keyboard', 'headset'],

    // Stationery brands
    'classmate': ['notebook', 'pen', 'pencil', 'eraser', 'sharpener', 'ruler'],
    'camlin': [
      'pen',
      'pencil',
      'eraser',
      'sharpener',
      'ruler',
      'highlighter',
      'glue',
    ],
    'staedtler': ['pen', 'pencil', 'eraser', 'sharpener', 'ruler', 'marker'],
    'faber castell': [
      'pen',
      'pencil',
      'eraser',
      'marker',
      'highlighter',
      'colored pencil',
    ],
    'pilot': ['pen', 'highlighter', 'marker'],
    'uni ball': ['pen', 'highlighter'],
    'casio': ['calculator', 'watch', 'keyboard'],

    // Personal care brands
    'colgate': ['toothbrush', 'toothpaste', 'mouthwash'],
    'oral b': ['toothbrush', 'toothpaste', 'electric toothbrush'],
    'pepsodent': ['toothbrush', 'toothpaste'],
    'head shoulders': ['shampoo', 'conditioner'],
    'pantene': ['shampoo', 'conditioner'],
    'dove': ['soap', 'shampoo', 'body wash', 'deodorant', 'moisturizer'],
    'nivea': [
      'moisturizer',
      'deodorant',
      'face wash',
      'body lotion',
      'lip balm',
    ],
    'garnier': ['face wash', 'moisturizer', 'shampoo', 'hair color'],

    // Clothing brands
    'levis': ['jeans', 'shirt', 'jacket', 'pants', 'shorts'],
    'h&m': ['shirt', 'pants', 'jacket', 'shorts', 'dress'],
    'zara': ['shirt', 'pants', 'jacket', 'shorts', 'dress'],
    'uniqlo': ['shirt', 'pants', 'jacket', 'shorts', 'underwear', 'socks'],
    'puma': ['shoe', 'shirt', 'bag', 'shorts', 'pants', 'cap', 'jacket'],
    'reebok': ['shoe', 'shirt', 'bag', 'shorts', 'pants', 'jacket'],

    // Food & kitchen brands
    'tupperware': ['lunch box', 'container', 'bottle', 'bowl', 'plate'],
    'lock lock': ['lunch box', 'container', 'bottle'],

    // Electronics accessories
    'logitech': ['mouse', 'keyboard', 'webcam', 'headset', 'speaker'],
    'microsoft': ['mouse', 'keyboard', 'laptop', 'tablet', 'charger'],
    'corsair': ['mouse', 'keyboard', 'headset', 'charger'],
    'razer': ['mouse', 'keyboard', 'headset', 'laptop', 'charger'],
    'anker': ['charger', 'power bank', 'cable', 'speaker', 'earphones'],
    'belkin': ['charger', 'cable', 'adapter', 'power bank'],
    'sandisk': ['flash drive', 'memory card', 'hard drive', 'ssd'],
    'seagate': ['hard drive', 'ssd', 'external drive'],
    'western digital': ['hard drive', 'ssd', 'external drive'],

    // Sports brands
    'wilson': ['tennis racket', 'ball', 'basketball', 'racket'],
    'yonex': ['badminton racket', 'tennis racket', 'racket'],
    'spalding': ['basketball', 'ball'],
    'decathlon': [
      'sports equipment',
      'bag',
      'shoe',
      'clothing',
      'shirt',
      'pants',
      'jacket',
      'ball',
      'racket',
      'mat',
    ],

    // Furniture & home
    'ikea': [
      'lamp',
      'mirror',
      'basket',
      'hanger',
      'pillow',
      'blanket',
      'desk',
      'chair',
    ],
    'philips': ['lamp', 'fan', 'speaker', 'earphones', 'charger', 'bulb'],
    'bajaj': ['fan', 'lamp'],
    'havells': ['fan', 'lamp', 'extension cord'],

    // Bags & accessories
    'american tourister': ['bag', 'backpack', 'laptop bag', 'travel bag'],
    'vip': ['bag', 'backpack', 'wallet'],
    'wildcraft': ['backpack', 'bag', 'bottle', 'cap'],
    'skybags': ['backpack', 'bag', 'laptop bag'],
    'fossil': ['watch', 'wallet', 'bag', 'sunglasses'],
    'tommy hilfiger': ['watch', 'wallet', 'bag', 'shirt', 'pants', 'jacket'],

    // New brands from research, focused on college students
    'north face': ['backpack', 'bag', 'jacket', 'cap', 'pants', 'shirt'],
    'patagonia': ['backpack', 'bag', 'jacket', 'shirt', 'pants', 'cap'],
    'jansport': ['backpack', 'bag', 'college bag', 'daypack'],
    'lululemon': [
      'pants',
      'shirt',
      'jacket',
      'bag',
      'shorts',
      'yoga mat',
      'cap',
      'socks',
    ],
    'under armour': [
      'shirt',
      'pants',
      'shoe',
      'jacket',
      'cap',
      'bag',
      'shorts',
      'socks',
    ],
    'converse': ['shoe', 'sneakers', 'bag', 'shirt'],
    'vans': ['shoe', 'sneakers', 'bag', 'cap', 'shirt'],
    'new balance': ['shoe', 'sneakers', 'shirt', 'pants'],
    'hollister': ['shirt', 'pants', 'jacket', 'shorts', 'jeans'],
    'aritzia': ['shirt', 'pants', 'jacket', 'dress'],
    'urban outfitters': ['shirt', 'pants', 'jacket', 'bag', 'accessories'],
    'champion': ['shirt', 'pants', 'jacket', 'shorts', 'cap'],
    'crocs': ['shoe', 'sandals', 'flip flops', 'slippers'],
    'hydro flask': ['bottle', 'thermos', 'tumbler', 'container'],
    'bose': ['headphones', 'earphones', 'speaker', 'headset'],
    'fitbit': ['watch', 'fitness tracker'],
    'amazon': [
      'kindle',
      'tablet',
      'e-reader',
      'speaker',
      'charger',
      'power bank',
    ],
    'muji': [
      'notebook',
      'pen',
      'bag',
      'shirt',
      'pants',
      'stationery',
      'towel',
      'pillow',
    ],
    'bic': ['pen', 'pencil', 'highlighter', 'marker'],
    'paper mate': ['pen', 'pencil', 'highlighter'],
    'zebra': ['pen', 'highlighter', 'marker'],
    'pentel': ['pen', 'pencil', 'eraser', 'highlighter'],
    'tombow': ['pen', 'marker', 'glue', 'highlighter'],
    'lamy': ['pen', 'fountain pen', 'notebook'],
    'kaweco': ['pen', 'fountain pen'],
    'pelikan': ['pen', 'fountain pen'],
    'twsbi': ['pen', 'fountain pen'],
    'visconti': ['pen', 'fountain pen'],
    'hobonichi': ['notebook', 'planner', 'diary'],
    'neutrogena': ['face wash', 'moisturizer', 'sunscreen', 'soap'],
    'cetaphil': ['face wash', 'moisturizer', 'soap'],
    'old spice': ['deodorant', 'body wash', 'shampoo', 'soap'],
    'axe': ['deodorant', 'body spray', 'shampoo', 'soap'],
    'gymshark': ['shirt', 'pants', 'shorts', 'jacket', 'bag'],
    'alphalete': ['shirt', 'pants', 'shorts', 'jacket'],
    'aerie': ['shirt', 'pants', 'underwear', 'bra'],
    'athleta': ['shirt', 'pants', 'shorts', 'jacket', 'yoga mat'],
    'beats': ['headphones', 'earphones', 'speaker', 'headset'],
    'harman kardon': ['speaker'],
    'meta': ['headset', 'vr headset'],
    '8bitdo': ['keyboard', 'mouse', 'controller'],
    'chipolo': ['keychain', 'tracker'],
    'fjallraven': ['backpack', 'bag', 'jacket'],
    'topo designs': ['backpack', 'bag'],
    'aer': ['backpack', 'bag'],
    'bellroy': ['wallet', 'bag', 'backpack'],
    'herschel': ['backpack', 'bag', 'wallet'],
    'able carry': ['backpack', 'bag'],
    'kokuyo': ['notebook', 'binder', 'pen', 'stationery'],
    'sakura': ['pen', 'marker', 'colored pencil'],
    'ticonderoga': ['pencil'],
    'elf': ['face wash', 'moisturizer', 'makeup'],
    'glow recipe': ['face wash', 'moisturizer'],
    'inkey list': ['face wash', 'moisturizer'],
    'vichy': ['moisturizer', 'face wash', 'sunscreen'],
    'weleda': ['moisturizer', 'face wash', 'body lotion'],
    'bliss': ['face wash', 'moisturizer', 'mask'],
    'farmhouse fresh': ['moisturizer', 'face wash'],
    'patchology': ['mask', 'eye patch'],
    'colourpop': ['makeup', 'lipstick'],
    'carhartt': ['jacket', 'pants', 'shirt', 'cap'],
    'vineyard vines': ['shirt', 'pants', 'jacket'],
    'abercrombie': ['shirt', 'pants', 'jacket'],
    'gap': ['shirt', 'pants', 'jacket'],
    'eastpak': ['backpack', 'bag'],
    'spigen': ['phone case', 'charger', 'cable'],
    'otterbox': ['phone case'],
    'nothing': ['phone', 'earphones'],
    'google': ['phone', 'pixel', 'watch', 'earphones', 'tablet', 'speaker'],
    'huawei': ['phone', 'watch', 'tablet', 'earphones', 'laptop'],
    'alienware': ['laptop', 'gaming laptop', 'mouse', 'keyboard'],
    'steelcase': ['chair', 'desk'],
    'herman miller': ['chair', 'desk'],
    'wyze': ['camera', 'speaker'],
  };
  // Get all possible search terms for a given word
  static Set<String> getSearchTerms(String query) {
    Set<String> searchTerms = {query.toLowerCase()};

    // Add synonyms
    for (var entry in synonymDictionary.entries) {
      if (entry.key.toLowerCase() == query.toLowerCase() ||
          entry.value.any(
            (synonym) => synonym.toLowerCase() == query.toLowerCase(),
          )) {
        searchTerms.add(entry.key.toLowerCase());
        searchTerms.addAll(entry.value.map((s) => s.toLowerCase()));
      }
    }

    // Add brand mappings
    for (var entry in brandMapping.entries) {
      if (entry.key.toLowerCase() == query.toLowerCase()) {
        searchTerms.addAll(entry.value.map((s) => s.toLowerCase()));
      }
      if (entry.value.any(
        (item) => item.toLowerCase() == query.toLowerCase(),
      )) {
        searchTerms.add(entry.key.toLowerCase());
      }
    }

    return searchTerms;
  }

  // Check if a post matches any of the search terms
  // static bool _postMatchesSearchTerms(PostModel post, Set<String> searchTerms) {
  //   final postFields = [
  //     post.title.toLowerCase(),
  //     post.description.toLowerCase(),
  //     post.category.toLowerCase(),
  //     post.properties?.toLowerCase() ?? '',
  //   ];

  //   return searchTerms.any(
  //     (term) => postFields.any((field) => field.contains(term)),
  //   );
  // }

  // Fuzzy search with similarity threshold
  // static List<PostModel> fuzzySearch(
  //   List<PostModel> posts,
  //   String query, {
  //   double threshold = 0.6,
  // }) {
  //   if (query.isEmpty) return posts;

  //   final searchTerms = getSearchTerms(query);
  //   final results = <PostModel>{};

  //   for (var post in posts) {
  //     double maxSimilarity = 0.0;

  //     // Check title
  //     for (var term in searchTerms) {
  //       final titleSimilarity = StringSimilarity.compareTwoStrings(
  //         post.title.toLowerCase(),
  //         term,
  //       );
  //       maxSimilarity = maxSimilarity > titleSimilarity
  //           ? maxSimilarity
  //           : titleSimilarity;

  //       // Also check if title contains the term
  //       if (post.title.toLowerCase().contains(term)) {
  //         maxSimilarity = 1.0;
  //         break;
  //       }
  //     }

  //     // Check description
  //     for (var term in searchTerms) {
  //       final descSimilarity = StringSimilarity.compareTwoStrings(
  //         post.description.toLowerCase(),
  //         term,
  //       );
  //       maxSimilarity = maxSimilarity > descSimilarity
  //           ? maxSimilarity
  //           : descSimilarity;

  //       // Also check if description contains the term
  //       if (post.description.toLowerCase().contains(term)) {
  //         maxSimilarity = 1.0;
  //         break;
  //       }
  //     }

  //     // Check category
  //     for (var term in searchTerms) {
  //       final catSimilarity = StringSimilarity.compareTwoStrings(
  //         post.category.toLowerCase(),
  //         term,
  //       );
  //       maxSimilarity = maxSimilarity > catSimilarity
  //           ? maxSimilarity
  //           : catSimilarity;
  //     }

  //     // Check properties
  //     for (var term in searchTerms) {
  //       final propSimilarity = StringSimilarity.compareTwoStrings(
  //         post.properties!.toLowerCase(),
  //         term,
  //       );
  //       maxSimilarity = maxSimilarity > propSimilarity
  //           ? maxSimilarity
  //           : propSimilarity;

  //       // Also check if description contains the term
  //       if (post.properties!.toLowerCase().contains(term)) {
  //         maxSimilarity = 1.0;
  //         break;
  //       }
  //     }

  //     // Add to results if similarity is above threshold
  //     if (maxSimilarity >= threshold) {
  //       results.add(post);
  //     }
  //   }

  //   // Sort by relevance (you could implement more sophisticated scoring)
  //   return results.toList();
  // }

  // // NEW METHOD: Get search suggestions based on actual posts in database
  // static List<String> getSearchSuggestions(
  //   String query,
  //   List<PostModel> posts, {
  //   int maxSuggestions = 4,
  // }) {
  //   if (query.isEmpty || posts.isEmpty) return [];

  //   final suggestions = <String>{};
  //   final queryLower = query.toLowerCase();

  //   // Get all potential search terms for the query
  //   final searchTerms = getSearchTerms(queryLower);

  //   // Check which search terms actually match posts in the database
  //   for (var term in searchTerms) {
  //     if (term.contains(queryLower)) {
  //       // Check if any post matches this term
  //       bool hasMatchingPost = posts.any(
  //         (post) => _postMatchesSearchTerms(post, {term}),
  //       );

  //       if (hasMatchingPost) {
  //         suggestions.add(term);
  //       }
  //     }
  //   }

  //   // Also check for direct matches in post titles, descriptions, etc.
  //   for (var post in posts) {
  //     final postFields = [
  //       post.title.toLowerCase(),
  //       post.description.toLowerCase(),
  //       post.category.toLowerCase(),
  //       post.properties?.toLowerCase() ?? '',
  //     ];

  //     for (var field in postFields) {
  //       // Split field into words and check for matches
  //       final words = field.split(RegExp(r'[\s,.-]+'));
  //       for (var word in words) {
  //         if (word.isNotEmpty && word.contains(queryLower) && word.length > 2) {
  //           suggestions.add(word);
  //         }
  //       }
  //     }
  //   }

  //   // Remove the exact query if it's in suggestions and sort by length (shorter first)
  //   final filteredSuggestions =
  //       suggestions.where((suggestion) => suggestion != queryLower).toList()
  //         ..sort((a, b) => a.length.compareTo(b.length));

  //   return filteredSuggestions.take(maxSuggestions).toList();
  // }

  // Fuzzy search with similarity threshold - FIXED VERSION
  static List<PostModel> fuzzySearch(
    List<PostModel> posts,
    String query, {
    double threshold = 0.6,
  }) {
    if (query.isEmpty) return posts;

    print("Starting fuzzy search with query: '$query'"); // Debug

    final searchTerms = getSearchTerms(query);
    print("Search terms: $searchTerms"); // Debug

    final results = <PostModel>{};

    for (var post in posts) {
      double maxSimilarity = 0.0;

      // Check title
      for (var term in searchTerms) {
        final titleSimilarity = StringSimilarity.compareTwoStrings(
          post.title.toLowerCase(),
          term,
        );
        maxSimilarity = maxSimilarity > titleSimilarity
            ? maxSimilarity
            : titleSimilarity;

        // Also check if title contains the term
        if (post.title.toLowerCase().contains(term)) {
          maxSimilarity = 1.0;
          break;
        }
      }

      // Check description
      for (var term in searchTerms) {
        final descSimilarity = StringSimilarity.compareTwoStrings(
          post.description.toLowerCase(),
          term,
        );
        maxSimilarity = maxSimilarity > descSimilarity
            ? maxSimilarity
            : descSimilarity;

        // Also check if description contains the term
        if (post.description.toLowerCase().contains(term)) {
          maxSimilarity = 1.0;
          break;
        }
      }

      // Check category
      for (var term in searchTerms) {
        final catSimilarity = StringSimilarity.compareTwoStrings(
          post.category.toLowerCase(),
          term,
        );
        maxSimilarity = maxSimilarity > catSimilarity
            ? maxSimilarity
            : catSimilarity;
      }

      // Check properties - FIXED: Handle null values properly
      if (post.properties != null && post.properties!.isNotEmpty) {
        for (var term in searchTerms) {
          final propSimilarity = StringSimilarity.compareTwoStrings(
            post.properties!.toLowerCase(),
            term,
          );
          maxSimilarity = maxSimilarity > propSimilarity
              ? maxSimilarity
              : propSimilarity;

          // Also check if properties contains the term
          if (post.properties!.toLowerCase().contains(term)) {
            maxSimilarity = 1.0;
            break;
          }
        }
      }

      // Add to results if similarity is above threshold
      if (maxSimilarity >= threshold) {
        results.add(post);
        print(
          "Added post '${post.title}' with similarity: $maxSimilarity",
        ); // Debug
      }
    }

    print("Total results found: ${results.length}"); // Debug
    return results.toList();
  }

  // Also fix the getSearchSuggestions method
  static List<String> getSearchSuggestions(
    String query,
    List<PostModel> posts, {
    int maxSuggestions = 4,
  }) {
    if (query.isEmpty || posts.isEmpty) return [];

    final suggestions = <String>{};
    final queryLower = query.toLowerCase();

    // Get all potential search terms for the query
    final searchTerms = getSearchTerms(queryLower);

    // Check which search terms actually match posts in the database
    for (var term in searchTerms) {
      if (term.contains(queryLower)) {
        // Check if any post matches this term
        bool hasMatchingPost = posts.any(
          (post) => _postMatchesSearchTerms(post, {term}),
        );

        if (hasMatchingPost) {
          suggestions.add(term);
        }
      }
    }

    // Also check for direct matches in post titles, descriptions, etc.
    for (var post in posts) {
      final postFields = [
        post.title.toLowerCase(),
        post.description.toLowerCase(),
        post.category.toLowerCase(),
        // FIXED: Handle null properties properly
        if (post.properties != null) post.properties!.toLowerCase(),
      ];

      for (var field in postFields) {
        if (field != null) {
          // Additional null check
          // Split field into words and check for matches
          final words = field.split(RegExp(r'[\s,.-]+'));
          for (var word in words) {
            if (word.isNotEmpty &&
                word.contains(queryLower) &&
                word.length > 2) {
              suggestions.add(word);
            }
          }
        }
      }
    }

    // Remove the exact query if it's in suggestions and sort by length (shorter first)
    final filteredSuggestions =
        suggestions.where((suggestion) => suggestion != queryLower).toList()
          ..sort((a, b) => a.length.compareTo(b.length));

    return filteredSuggestions.take(maxSuggestions).toList();
  }

  // Fix the helper method too
  static bool _postMatchesSearchTerms(PostModel post, Set<String> searchTerms) {
    final postFields = [
      post.title.toLowerCase(),
      post.description.toLowerCase(),
      post.category.toLowerCase(),
      // FIXED: Handle null properties properly
      if (post.properties != null) post.properties!.toLowerCase(),
    ];

    return searchTerms.any(
      (term) =>
          postFields.any((field) => field != null && field.contains(term)),
    );
  }

  // DEPRECATED: Keep for backward compatibility, but should not be used
  @deprecated
  static List<String> getSearchSuggestionsOld(
    String query, {
    int maxSuggestions = 5,
  }) {
    if (query.isEmpty) return [];

    final suggestions = <String>{};
    final queryLower = query.toLowerCase();

    // Add matching synonyms
    for (var entry in synonymDictionary.entries) {
      if (entry.key.toLowerCase().contains(queryLower)) {
        suggestions.add(entry.key);
      }
      for (var synonym in entry.value) {
        if (synonym.toLowerCase().contains(queryLower)) {
          suggestions.add(synonym);
        }
      }
    }

    // Add matching brands
    for (var entry in brandMapping.entries) {
      if (entry.key.toLowerCase().contains(queryLower)) {
        suggestions.add(entry.key);
      }
    }

    return suggestions.take(maxSuggestions).toList();
  }
}
