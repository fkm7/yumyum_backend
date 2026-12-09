-- Demo catalog: categories, cuisines, restaurants and products for local
-- development, CI and integration tests.
--
-- Not a migration: production data is managed separately. Applied by
-- `dart run bin/migrate.dart --seed`; every insert is idempotent
-- (ON CONFLICT DO NOTHING), so re-running it is safe.

-- Food categories: the only kind of category. A product belongs to one; a
-- restaurant's categories are those of its products. "All" is the search
-- screen's catch-all chip and has no products of its own.
INSERT INTO categories (id, title_en, title_ru, title_uz, icon) VALUES
  (0, 'All', 'Все', 'Barchasi', '/assets/categories/all.svg'),
  (1, 'Burgers', 'Бургеры', 'Burgerlar', '/assets/categories/burger.svg'),
  (2, 'Pizza', 'Пицца', 'Pizza', '/assets/categories/pizza.svg'),
  (3, 'Sushi', 'Суши', 'Sushi', '/assets/categories/sushi.svg'),
  (4, 'Salads', 'Салаты', 'Salatlar', '/assets/categories/salad.svg'),
  (5, 'Pasta', 'Паста', 'Pasta', '/assets/categories/spaghetti.svg'),
  (6, 'Grill', 'Гриль', 'Grill', '/assets/categories/grill.svg'),
  (7, 'Dessert', 'Десерт', 'Shirinlik', '/assets/categories/cupcake.svg'),
  (8, 'Soups', 'Супы', 'Sho''rvalar', '/assets/categories/soup.svg'),
  (9, 'Sides', 'Закуски', 'Gazaklar', '/assets/categories/sides.svg')
ON CONFLICT (id) DO NOTHING;

INSERT INTO cuisines (id, title_en, title_ru, title_uz, icon) VALUES
  (0, 'All', 'Все', 'Barchasi', NULL),
  (1, 'American', 'Американская', 'Amerika oshxonasi', '/assets/cuisines/american.jpg'),
  (2, 'Italian', 'Итальянская', 'Italyan oshxonasi', '/assets/cuisines/italian.jpg'),
  (3, 'Japanese', 'Японская', 'Yapon oshxonasi', '/assets/cuisines/japanese.jpg'),
  (4, 'Ukrainian', 'Украинская', 'Ukrain oshxonasi', '/assets/cuisines/ukrainian.jpg'),
  (5, 'Thai', 'Тайская', 'Tay oshxonasi', '/assets/cuisines/thai.jpg'),
  (6, 'Chinese', 'Китайская', 'Xitoy oshxonasi', '/assets/cuisines/chinese.jpg'),
  (7, 'Korean', 'Корейская', 'Koreys oshxonasi', '/assets/cuisines/korean.jpg')
ON CONFLICT (id) DO NOTHING;

INSERT INTO restaurants (
  id, name, is_open, rating, logo, address, image, cuisine,
  start_time, end_time, description, phone_number, delivery_cost,
  min_delivery_time, max_delivery_time, free_delivery_from
) VALUES
  (
    1, 'Burger House', true, 4.5, '/assets/restaurants/bh_logo.jpg',
    '{"latitude":41.2995,"longitude":69.2401,"type":"other","street":"123 Amir Temur Ave","city":"Tashkent","country":"Uzbekistan","isDefault":false}',
    '/assets/restaurants/burgerhouse.jpg', 1, '09:00', '23:00',
    'Best smash burgers in town', '+998901234567', 5000.0, 20, 40, 50000.0
  ),
  (
    2, 'Pizza Palace', true, 4.2, '/assets/restaurants/pp_logo.jpg',
    '{"latitude":41.3111,"longitude":69.2797,"type":"other","street":"456 Navoi St","city":"Tashkent","country":"Uzbekistan","isDefault":false}',
    '/assets/restaurants/pizzapalace.jpg', 2, '10:00', '22:00',
    'Authentic Italian pizza baked in a wood oven', '+998907654321', 3000.0, 30, 50, 80000.0
  ),
  (
    3, 'Sushi World', false, 4.8, '/assets/restaurants/sw_logo.jpg',
    '{"latitude":41.2887,"longitude":69.2126,"type":"other","street":"789 Yunusabad Blvd","city":"Tashkent","country":"Uzbekistan","isDefault":false}',
    '/assets/restaurants/sushiworld.jpg', 3, '11:00', '21:00',
    'Premium Japanese cuisine made fresh daily', '+998909876543', 7000.0, 40, 60, 100000.0
  ),
  (
    4, 'Grill Master', true, 4.6, '/assets/restaurants/gm_logo.jpg',
    '{"latitude":41.3275,"longitude":69.2817,"type":"other","street":"12 Mustaqillik Ave","city":"Tashkent","country":"Uzbekistan","isDefault":false}',
    '/assets/restaurants/grillmaster.jpg', 1, '10:00', '23:00',
    'Flame-grilled burgers and steaks', '+998901112233', 4000.0, 25, 45, 60000.0
  ),
  (
    5, 'Napoli Pizzeria', true, 4.3, '/assets/restaurants/np_logo.jpg',
    '{"latitude":41.3054,"longitude":69.2437,"type":"other","street":"88 Buyuk Ipak Yoli","city":"Tashkent","country":"Uzbekistan","isDefault":false}',
    '/assets/restaurants/napolipizzeria.jpg', 2, '11:00', '23:00',
    'Wood-fired Neapolitan-style pizza', '+998904445566', 3500.0, 30, 55, 70000.0
  ),
  (
    6, 'Tokyo Sushi Bar', true, 4.4, '/assets/restaurants/tsb_logo.jpg',
    '{"latitude":41.3167,"longitude":69.2500,"type":"other","street":"5 Shota Rustaveli St","city":"Tashkent","country":"Uzbekistan","isDefault":false}',
    '/assets/restaurants/tokyosushibar.jpg', 3, '11:00', '22:00',
    'Contemporary Japanese rolls and sashimi', '+998907778899', 6000.0, 35, 60, 90000.0
  ),
  (
    7, 'Cheesy Slice', true, 4.1, '/assets/restaurants/cs_logo.jpg',
    '{"latitude":41.2833,"longitude":69.2167,"type":"other","street":"200 Chilanzar St","city":"Tashkent","country":"Uzbekistan","isDefault":false}',
    '/assets/restaurants/cheesyslice.jpg', 2, '12:00', '22:00',
    'Thick-crust pizza loaded with cheese', '+998901239876', 4500.0, 25, 50, 60000.0
  ),
  (
    8, 'Bangkok Garden', true, 4.7, '/assets/restaurants/bg_logo.jpg',
    '{"latitude":41.3020,"longitude":69.2650,"type":"other","street":"14 Furkat St","city":"Tashkent","country":"Uzbekistan","isDefault":false}',
    '/assets/restaurants/bangkok_garden.jpg', 5, '11:00', '22:00',
    'Authentic Thai street food and curries', '+998901110022', 5500.0, 30, 50, 75000.0
  ),
  (
    9, 'Dragon Palace', true, 4.3, '/assets/restaurants/dp_logo.jpg',
    '{"latitude":41.3100,"longitude":69.2300,"type":"other","street":"77 Mirzo Ulugbek Ave","city":"Tashkent","country":"Uzbekistan","isDefault":false}',
    '/assets/restaurants/dragon_palace.jpg', 6, '10:00', '23:00',
    'Traditional Chinese dim sum and wok dishes', '+998905556677', 4000.0, 25, 45, 65000.0
  ),
  (
    10, 'Seoul Kitchen', true, 4.5, '/assets/restaurants/sk_logo.jpg',
    '{"latitude":41.2960,"longitude":69.2800,"type":"other","street":"32 Olmazor St","city":"Tashkent","country":"Uzbekistan","isDefault":false}',
    '/assets/restaurants/seoul_kitchen.jpg', 7, '11:00', '23:00',
    'Korean BBQ and comfort food made from scratch', '+998909998877', 5000.0, 30, 55, 70000.0
  ),
  (
    11, 'Pasta Studio', true, 4.6, '/assets/restaurants/ps_logo.jpg',
    '{"latitude":41.3080,"longitude":69.2550,"type":"other","street":"9 Kichik Halqa Yoli","city":"Tashkent","country":"Uzbekistan","isDefault":false}',
    '/assets/restaurants/pasta_studio.jpg', 2, '11:00', '22:30',
    'Hand-rolled fresh pasta and classic Italian sauces', '+998901234000', 3500.0, 25, 45, 60000.0
  ),
  (
    12, 'Spice Republic', true, 4.4, '/assets/restaurants/sr_logo.jpg',
    '{"latitude":41.2900,"longitude":69.2700,"type":"other","street":"55 Yusuf Xos Hojib St","city":"Tashkent","country":"Uzbekistan","isDefault":false}',
    '/assets/restaurants/spice_republic.jpg', 5, '10:30', '22:30',
    'Bold Thai flavours — tom yum, massaman, and more', '+998903334455', 5000.0, 30, 50, 70000.0
  )
ON CONFLICT (id) DO NOTHING;

-- Update descriptions and ratings for previously stub restaurants
UPDATE restaurants SET
  description = 'Contemporary Japanese rolls and sashimi',
  rating = 4.4
WHERE id = 6 AND description = 'Newly opened — menu coming soon';

UPDATE restaurants SET
  description = 'Thick-crust pizza loaded with cheese',
  rating = 4.1
WHERE id = 7 AND description = 'Newly opened — menu coming soon';

INSERT INTO products (
  id, restaurant_id, category, price, status, title_en, title_ru, title_uz, image, description, unit
) VALUES
  -- Burger House (1) – Burgers & Sides
  (1,  1, 1, 25000.0, 'available', 'Classic Burger',       'Классический бургер',      'Klassik burger',          '/assets/products/classic_burger.jpg',    'Beef patty with lettuce, tomato, and cheese',          '250g'),
  (2,  1, 1, 35000.0, 'available', 'Double Smash Burger',  'Двойной смэш бургер',      'Ikki qatlamli burger',    '/assets/products/double_smash_burger.jpg',     'Two smashed beef patties with special sauce',          '350g'),
  (3,  1, 9, 12000.0, 'available', 'Crispy Fries',         'Хрустящая картошка',       'Qovurilgan kartoshka',    '/assets/products/crispy_fries.jpg',             'Golden crispy french fries',                           '150g'),
  (16, 1, 1, 42000.0, 'available', 'Truffle Mushroom Burger', 'Бургер с трюфельными грибами', 'Trüfelli qo''ziqorin burgeri', '/assets/products/ribeye_burger.jpg', 'Beef patty with sautéed mushrooms and truffle aioli', '300g'),
  (17, 1, 7, 15000.0, 'available', 'Chocolate Shake',      'Шоколадный милкшейк',      'Shokoladli milkshake',    '/assets/products/chocolate_lava_cake.jpg', 'Thick and creamy chocolate milkshake',               '400ml'),

  -- Pizza Palace (2) – Pizza & Salads
  (4,  2, 2, 45000.0, 'available', 'Margherita Pizza',     'Пицца Маргарита',          'Margarita pizza',         '/assets/products/margherita_pizza.jpg',        'Classic tomato sauce with fresh mozzarella',           '500g'),
  (5,  2, 2, 55000.0, 'available', 'Pepperoni Pizza',      'Пицца Пепперони',          'Pepperoni pizza',         '/assets/products/pepperoni_pizza.jpg',         'Loaded with spicy pepperoni slices',                   '550g'),
  (6,  2, 4, 15000.0, 'available', 'Caesar Salad',         'Салат Цезарь',             'Sezar salati',            '/assets/products/caesar_salad.jpg',            'Romaine lettuce with caesar dressing and croutons',    '200g'),
  (18, 2, 2, 60000.0, 'available', 'BBQ Chicken Pizza',    'Пицца BBQ с курицей',      'BBQ tovuqli pizza',       '/assets/products/bbq_chicken_pizza.jpg', 'Grilled chicken, BBQ sauce, red onion, and cheddar',   '550g'),
  (19, 2, 4, 18000.0, 'available', 'Greek Salad',          'Греческий салат',          'Grek salati',             '/assets/products/greek_salad.jpg',            'Tomatoes, cucumber, olives, feta, and oregano',        '220g'),

  -- Sushi World (3) – Sushi & Soups
  (7,  3, 3, 35000.0, 'available', 'Salmon Roll',          'Ролл с лососем',           'Salmon roll',             '/assets/products/salmon_roll.jpg',       'Fresh salmon with cucumber and avocado',               '300g'),
  (8,  3, 3, 40000.0, 'available', 'Dragon Roll',          'Ролл Дракон',              'Dragon roll',             '/assets/products/dragon_roll.jpg',       'Shrimp tempura topped with avocado',                   '320g'),
  (9,  3, 8, 28000.0, 'available', 'Miso Soup',            'Мисо суп',                 'Miso sho''rva',           '/assets/products/miso_soup.jpg',              'Traditional Japanese miso soup with tofu',             '350ml'),
  (20, 3, 3, 38000.0, 'available', 'Tuna Sashimi',         'Сашими из тунца',          'Tunets sashimi',          '/assets/products/tuna_sashimi.jpg',         'Premium bluefin tuna, thinly sliced',                  '180g'),
  (21, 3, 9, 20000.0, 'available', 'Edamame',              'Эдамаме',                  'Edamame',                 '/assets/products/edamame.jpg',           'Steamed salted edamame pods',                          '200g'),

  -- Grill Master (4) – Burgers & Sides
  (10, 4, 1, 30000.0, 'available', 'Ribeye Burger',        'Бургер Рибай',             'Ribay burger',            '/assets/products/ribeye_burger.jpg',     'Grilled ribeye patty with smoked cheddar',             '300g'),
  (11, 4, 1, 22000.0, 'available', 'BBQ Bacon Burger',     'Бургер БАРБЕКЮ с беконом', 'BBQ bekonli burger',      '/assets/products/bbq_bacon_burger.jpg',        'Beef patty with bacon and barbecue sauce',             '280g'),
  (12, 4, 9, 14000.0, 'available', 'Onion Rings',          'Луковые кольца',           'Piyoz halqalari',         '/assets/products/onion_rings.jpg',       'Crispy battered onion rings',                          '150g'),
  (22, 4, 6, 85000.0, 'available', 'Ribeye Steak 300g',    'Стейк Рибай 300г',         'Ribay steak 300g',        '/assets/products/ribeye_steak.jpg',     'Prime cut, cooked to your preference',                 '300g'),
  (23, 4, 7, 22000.0, 'available', 'Chocolate Lava Cake',  'Шоколадный фонтан',        'Shokoladli lava tort',    '/assets/products/chocolate_lava_cake.jpg', 'Warm chocolate cake with a molten centre',           '180g'),

  -- Napoli Pizzeria (5) – Pizza & Sides
  (13, 5, 2, 48000.0, 'available', 'Quattro Formaggi',     'Кватро Формаджи',          'Quattro Formaggi',        '/assets/products/quattro_formaggi.jpg',  'Four-cheese pizza with a crispy crust',                '500g'),
  (14, 5, 2, 52000.0, 'available', 'Diavola Pizza',        'Пицца Дьявола',            'Diavola pizza',           '/assets/products/diavola_pizza.jpg',           'Spicy salami with chili-infused oil',                  '520g'),
  (15, 5, 9, 18000.0, 'available', 'Garlic Bread',         'Чесночный хлеб',           'Sarimsoqli non',          '/assets/products/garlic_bread.jpg',      'Toasted baguette with garlic butter',                  '200g'),
  (24, 5, 7, 25000.0, 'available', 'Tiramisu',             'Тирамису',                 'Tiramisu',                '/assets/products/tiramisu.jpg',          'Classic Italian dessert with mascarpone and espresso', '180g'),
  (25, 5, 4, 16000.0, 'available', 'Caprese Salad',        'Салат Капрезе',            'Kaprese salati',          '/assets/products/caprese_salad.jpg',            'Fresh tomatoes, mozzarella, and basil with olive oil', '200g'),

  -- Tokyo Sushi Bar (6) – Sushi & Soups
  (26, 6, 3, 32000.0, 'available', 'Spicy Tuna Roll',      'Острый ролл с тунцом',     'O''tkir tunets roll',     '/assets/products/tuna_roll.jpg',         'Tuna and sriracha mayo, topped with sesame seeds',     '280g'),
  (27, 6, 3, 36000.0, 'available', 'Philadelphia Roll',    'Ролл Филадельфия',         'Filadelfiya roll',        '/assets/products/philadelphia_roll.jpg',       'Cream cheese, salmon, and cucumber',                   '300g'),
  (28, 6, 8, 25000.0, 'available', 'Ramen',                'Рамен',                    'Ramen',                   '/assets/products/ramen.jpg',              'Rich pork broth with noodles, egg, and chashu',        '500ml'),
  (29, 6, 3, 44000.0, 'available', 'Rainbow Roll',         'Радужный ролл',            'Kamalak roll',            '/assets/products/rainbow_roll.jpg',       'California roll topped with assorted sashimi',         '340g'),
  (30, 6, 9, 18000.0, 'available', 'Gyoza',                'Гёдза',                    'Gyoza',                   '/assets/products/gyoza.jpg',           'Pan-fried Japanese dumplings with dipping sauce',      '200g'),

  -- Cheesy Slice (7) – Pizza & Desserts
  (31, 7, 2, 50000.0, 'available', 'Cheese Explosion',     'Пицца Сырной взрыв',       'Pishloq portlash pizza',  '/assets/products/quattro_formaggi.jpg',  'Six types of melted cheese on a thick crust',          '550g'),
  (32, 7, 2, 47000.0, 'available', 'BBQ Chicken Pizza',    'Пицца BBQ с курицей',      'BBQ tovuqli pizza',       '/assets/products/bbq_chicken_pizza.jpg', 'Smoky BBQ base, grilled chicken, and jalapeños',       '540g'),
  (33, 7, 7, 20000.0, 'available', 'Cheesecake Slice',     'Чизкейк',                  'Chizkeyk',                '/assets/products/cheesecake.jpg',          'New York-style cheesecake with berry compote',         '160g'),
  (34, 7, 9, 12000.0, 'available', 'Mozzarella Sticks',    'Моцарелла стики',          'Motsarella stiklar',      '/assets/products/mozzarella_sticks.jpg',       'Fried mozzarella sticks with marinara sauce',          '180g'),

  -- Bangkok Garden (8) – Thai (Soups, Salads, Sides)
  (35, 8, 8, 32000.0, 'available', 'Tom Yum Soup',         'Суп Том Ям',               'Tom yum sho''rvasi',      '/assets/products/tom_yum.jpg',           'Classic Thai hot-and-sour prawn soup',                 '400ml'),
  (36, 8, 8, 35000.0, 'available', 'Green Curry',          'Зелёное карри',            'Yashil kari',             '/assets/products/green_curry.jpg',       'Coconut milk curry with chicken and Thai basil',       '350g'),
  (37, 8, 4, 28000.0, 'available', 'Pad Thai',             'Пад Тай',                  'Pad Tai',                 '/assets/products/pad_thai.jpg',          'Stir-fried rice noodles with shrimp, egg, and peanuts','300g'),
  (38, 8, 9, 22000.0, 'available', 'Spring Rolls',         'Спринг-роллы',             'Spring roll',             '/assets/products/edamame.jpg',           'Crispy vegetable rolls with sweet chilli dipping sauce','180g'),
  (39, 8, 7, 24000.0, 'available', 'Mango Sticky Rice',   'Манго с липким рисом',     'Mango va yopishqoq guruch','/assets/products/tiramisu.jpg',         'Sweet glutinous rice with fresh mango and coconut cream','250g'),

  -- Dragon Palace (9) – Chinese (Sides, Soups, Salads)
  (40, 9, 9, 28000.0, 'available', 'Dim Sum Basket',       'Корзина димсам',           'Dim sum savati',          '/assets/products/dim_sum.jpg',           'Assorted steamed dumplings: har gow, siu mai, cheung fun','240g'),
  (41, 9, 8, 25000.0, 'available', 'Hot and Sour Soup',   'Кисло-острый суп',         'Achchiq-nordon sho''rva', '/assets/products/miso.jpg',             'Silken tofu, mushrooms, egg drop in a spicy broth',    '400ml'),
  (42, 9, 9, 32000.0, 'available', 'Kung Pao Chicken',    'Курица Гунбао',            'Kung Pao tovuq',          '/assets/products/kung_pao.jpg',          'Diced chicken with peanuts, chillies, and Sichuan pepper','320g'),
  (43, 9, 9, 28000.0, 'available', 'Yangzhou Fried Rice', 'Жареный рис Янчжоу',       'Yangzhou qovurilgan guruchi','/assets/products/fried_rice.jpg',     'Wok-fried jasmine rice with shrimp, egg, and vegetables','350g'),
  (44, 9, 7, 20000.0, 'available', 'Mango Pudding',       'Манговый пудинг',          'Mango pudding',           '/assets/products/tiramisu.jpg',          'Silky Hong Kong-style mango pudding with cream',       '150g'),

  -- Seoul Kitchen (10) – Korean (Grill, Soups, Sides)
  (45, 10, 6, 65000.0, 'available', 'Korean BBQ Platter', 'Корейское барбекю',         'Koreys barbekyu',         '/assets/products/korean_bbq.jpg',        'Marinated beef short ribs and pork belly, grill-your-own','400g'),
  (46, 10, 8, 30000.0, 'available', 'Bibimbap',           'Бибимбап',                  'Bibimbap',                '/assets/products/bibimbap.jpg',          'Rice bowl with seasonal vegetables, egg, and gochujang','450g'),
  (47, 10, 8, 32000.0, 'available', 'Sundubu Jjigae',     'Суп Сундубу',               'Sundubu jjigae',          '/assets/products/tom_yum.jpg',           'Silken tofu stew with seafood and kimchi',             '500ml'),
  (48, 10, 9, 18000.0, 'available', 'Japchae',            'Чапче',                     'Japchae',                 '/assets/products/pad_thai.jpg',          'Stir-fried sweet potato glass noodles with vegetables','250g'),
  (49, 10, 7, 22000.0, 'available', 'Bingsu',             'Бинсу',                     'Bingsu',                  '/assets/products/tiramisu.jpg',          'Shaved ice dessert with red bean paste and condensed milk','350g'),

  -- Pasta Studio (11) – Pasta, Salads, Desserts
  (50, 11, 5, 42000.0, 'available', 'Spaghetti Carbonara','Спагетти Карбонара',        'Spagetti Karbonara',      '/assets/products/spaghetti_carbonara.jpg','Guanciale, egg yolk, pecorino, and black pepper',     '350g'),
  (51, 11, 5, 45000.0, 'available', 'Fettuccine Alfredo', 'Феттучине Альфредо',        'Fettuccine Alfredo',      '/assets/products/fettuccine_alfredo.jpg','Hand-rolled fettuccine in a rich parmesan cream sauce','360g'),
  (52, 11, 5, 48000.0, 'available', 'Pappardelle Bolognese','Папарделле Болоньезе',    'Pappardelle Bolonez',     '/assets/products/spaghetti_carbonara.jpg','Slow-braised beef ragù with fresh egg pappardelle',   '380g'),
  (53, 11, 4, 20000.0, 'available', 'Panzanella Salad',   'Салат Панцанелла',          'Pantsanella salati',      '/assets/products/caesar.jpg',            'Tuscan bread salad with tomatoes, basil, and capers', '220g'),
  (54, 11, 7, 24000.0, 'available', 'Panna Cotta',        'Панна Котта',               'Panna Cotta',             '/assets/products/tiramisu.jpg',          'Vanilla cream with berry coulis',                      '160g'),

  -- Spice Republic (12) – Thai (Soups, Salads, Sides, Desserts)
  (55, 12, 8, 34000.0, 'available', 'Massaman Curry',     'Карри Массаман',            'Massaman kari',           '/assets/products/green_curry.jpg',       'Slow-cooked beef with potatoes in rich massaman sauce','380g'),
  (56, 12, 4, 25000.0, 'available', 'Som Tum',            'Салат Сом Там',             'Som Tam salati',          '/assets/products/caesar.jpg',            'Spicy green papaya salad with peanuts and lime',       '200g'),
  (57, 12, 8, 30000.0, 'available', 'Tom Kha Gai',        'Суп Том Кха Гай',           'Tom Kha Gai sho''rvasi',  '/assets/products/tom_yum.jpg',           'Coconut milk soup with chicken and galangal',          '400ml'),
  (58, 12, 9, 26000.0, 'available', 'Pad See Ew',         'Пад Си Ью',                 'Pad See Ew',              '/assets/products/pad_thai.jpg',          'Wide rice noodles stir-fried with egg and Chinese broccoli','320g'),
  (59, 12, 7, 22000.0, 'available', 'Coconut Ice Cream',  'Мороженое из кокоса',       'Kokos muzqaymoq',         '/assets/products/tiramisu.jpg',          'Homemade coconut ice cream served in a coconut shell', '200g')
ON CONFLICT (id) DO NOTHING;


-- Demo offers: one of each rule, so every promo code rejection is reachable.
INSERT INTO offers
  (id, promo_code, title_en, title_ru, title_uz, description_en,
   description_ru, description_uz, discount_type, discount_value,
   min_order_amount, max_discount, restaurant_id, starts_at, expires_at,
   usage_limit, per_user_limit)
VALUES
  (1, 'WELCOME10', '10% off your first order', 'Скидка 10% на первый заказ',
   'Birinchi buyurtmaga 10% chegirma', 'Up to 20 000 off.',
   'Скидка до 20 000.', '20 000 gacha chegirma.', 'percent', 10,
   NULL, 20000, NULL, NULL, NULL, NULL, 1),
  (2, 'SAVE5000', '5 000 off from 30 000', 'Скидка 5 000 от 30 000',
   '30 000 dan 5 000 chegirma', 'On orders of 30 000 or more.',
   'При заказе от 30 000.', '30 000 va undan ortiq buyurtmalarga.',
   'fixed', 5000, 30000, NULL, NULL, NULL, NULL, NULL, NULL),
  (3, 'BURGER20', '20% off at Burger House', 'Скидка 20% в Burger House',
   'Burger House da 20% chegirma', 'Three times per customer.',
   'Три раза на покупателя.', 'Har bir mijozga uch marta.',
   'percent', 20, NULL, NULL, 1, NULL, NULL, 100, 3),
  (4, 'EXPIRED', 'Expired offer', 'Истёкшее предложение',
   'Muddati o''tgan taklif', 'For testing.', 'Для тестов.', 'Sinov uchun.',
   'fixed', 1000, NULL, NULL, NULL, '2025-01-01T00:00:00Z',
   '2025-02-01T00:00:00Z', NULL, NULL),
  (5, 'THAI20', '20% off at Bangkok Garden', 'Скидка 20% в Bangkok Garden',
   'Bangkok Garden da 20% chegirma', 'Valid this week only.',
   'Только на этой неделе.', 'Faqat shu hafta.', 'percent', 20,
   NULL, 25000, 8, NULL, NULL, 200, 2),
  (6, 'PASTA15', '15% off at Pasta Studio', 'Скидка 15% в Pasta Studio',
   'Pasta Studio da 15% chegirma', 'On pasta dishes only.',
   'Только на пасту.', 'Faqat pasta taomlariga.', 'percent', 15,
   NULL, 20000, 11, NULL, NULL, 150, 2)
ON CONFLICT (id) DO NOTHING;
