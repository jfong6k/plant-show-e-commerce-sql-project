import random
from datetime import datetime, timedelta

random.seed(7)

# ---------------- CATEGORIES ----------------
categories = [
    (1, "Indoor Plants", None),
    (2, "Outdoor Plants", None),
    (3, "Succulents & Cacti", None),
    (4, "Planters & Pots", None),
    (5, "Soil & Fertilizer", None),
    (6, "Tools & Accessories", None),
    (7, "Seeds", None),
    (8, "Rare & Exotic Plants", 1),
    (9, "Flowering Plants", 2),
]

# ---------------- CUSTOMERS ----------------
first_names = ["James","Maria","Wei","Aisha","Liam","Sofia","Noah","Emma","Carlos","Yuki",
               "Olivia","Ethan","Priya","Lucas","Mia","Ahmed","Isabella","Daniel","Grace","Mohammed",
               "Chloe","Ryan","Fatima","Hiroshi","Ava","Diego","Zara","Kevin","Layla","Sam"]
last_names = ["Smith","Garcia","Chen","Khan","Johnson","Rossi","Kim","Brown","Martinez","Tanaka",
              "Davis","Lee","Patel","Nguyen","Wilson","Ali","Rodriguez","Anderson","Taylor","Hassan",
              "Moore","Clark","Ibrahim","Sato","Lewis","Torres","Ahmed","White","Hussain","Walker"]
cities_states_countries = [
    ("Los Angeles","CA","USA"),("Portland","OR","USA"),("Austin","TX","USA"),
    ("Denver","CO","USA"),("Seattle","WA","USA"),("Toronto","ON","Canada"),
    ("Vancouver","BC","Canada"),("London","England","UK"),("Bristol","England","UK"),
    ("Sydney","NSW","Australia"),("Melbourne","VIC","Australia"),("Berlin","Berlin","Germany"),
    ("Amsterdam","NH","Netherlands"),("Auckland","AUK","New Zealand"),("San Francisco","CA","USA"),
]
segments = ["standard"]*7 + ["vip"]*2 + ["wholesale"]*1   # wholesale = florists/offices

customers = []
start = datetime(2023,1,1)
for i in range(1, 61):
    fn, ln = random.choice(first_names), random.choice(last_names)
    city, state, country = random.choice(cities_states_countries)
    signup = start + timedelta(days=random.randint(0, 600))
    customers.append((i, fn, ln, f"{fn.lower()}.{ln.lower()}{i}@example.com",
                       city, state, country, signup.date(), random.choice(segments)))

# ---------------- PRODUCTS ----------------
# (name, category_id, price, cost, light, difficulty, pet_safe)
product_catalog = [
    ("Monstera Deliciosa",1,44.99,18.00,"bright_indirect","easy",False),
    ("Fiddle Leaf Fig",1,64.99,26.00,"bright_indirect","difficult",False),
    ("Snake Plant",1,24.99,9.00,"low","easy",False),
    ("Pothos Golden",1,18.99,6.50,"low","easy",False),
    ("ZZ Plant",1,29.99,11.00,"low","easy",False),
    ("Peace Lily",1,26.99,10.00,"medium","easy",False),
    ("Boston Fern",1,22.99,8.50,"medium","moderate",True),
    ("Calathea Orbifolia",1,34.99,14.00,"medium","difficult",True),
    ("Rubber Plant",1,32.99,13.00,"bright_indirect","easy",False),
    ("Spider Plant",1,16.99,5.50,"medium","easy",True),
    ("Philodendron Birkin",8,39.99,16.00,"bright_indirect","moderate",False),
    ("Alocasia Polly",8,49.99,20.00,"bright_indirect","difficult",False),
    ("Variegated Monstera",8,149.99,65.00,"bright_indirect","moderate",False),
    ("Anthurium Crystallinum",8,89.99,38.00,"bright_indirect","difficult",False),
    ("String of Turtles",8,27.99,10.00,"bright_indirect","moderate",True),

    ("Japanese Maple (2ft)",2,79.99,32.00,"full_sun","moderate",True),
    ("Lavender Plant",2,14.99,4.50,"full_sun","easy",True),
    ("Boxwood Shrub",2,34.99,14.00,"full_sun","easy",True),
    ("Hosta Plant",2,17.99,6.00,"medium","easy",True),
    ("Climbing Rose Bush",9,29.99,11.00,"full_sun","moderate",True),
    ("Hydrangea",9,32.99,13.00,"medium","moderate",True),
    ("Peony",9,24.99,9.00,"full_sun","moderate",True),
    ("Dahlia Tubers (Set of 3)",9,19.99,7.00,"full_sun","moderate",True),

    ("Echeveria Elegans",3,9.99,3.00,"bright_indirect","easy",True),
    ("Barrel Cactus",3,19.99,7.00,"full_sun","easy",True),
    ("Jade Plant",3,14.99,5.00,"bright_indirect","easy",False),
    ("Haworthia Zebra",3,11.99,4.00,"bright_indirect","easy",True),
    ("Aloe Vera",3,13.99,5.00,"bright_indirect","easy",False),
    ("Lithops (Living Stones)",3,16.99,6.50,"full_sun","moderate",True),

    ("Ceramic Planter 6in",4,22.99,8.00,None,None,None),
    ("Terracotta Pot 8in",4,14.99,4.50,None,None,None),
    ("Hanging Macrame Planter",4,29.99,10.00,None,None,None),
    ("Self-Watering Planter",4,34.99,13.00,None,None,None),
    ("Ceramic Planter 10in",4,32.99,12.00,None,None,None),
    ("Plant Stand (3-tier)",4,49.99,19.00,None,None,None),

    ("Organic Potting Mix 8qt",5,12.99,4.00,None,None,None),
    ("Cactus & Succulent Soil 4qt",5,9.99,3.00,None,None,None),
    ("Liquid Fertilizer 16oz",5,15.99,5.50,None,None,None),
    ("Slow-Release Fertilizer Spikes",5,10.99,3.50,None,None,None),
    ("Orchid Bark Mix",5,11.99,4.00,None,None,None),

    ("Pruning Shears",6,19.99,7.00,None,None,None),
    ("Watering Can 1.5L",6,17.99,6.00,None,None,None),
    ("Moisture Meter",6,13.99,4.50,None,None,None),
    ("Grow Light (LED)",6,44.99,18.00,None,None,None),
    ("Plant Mister Spray Bottle",6,9.99,3.00,None,None,None),

    ("Basil Seeds",7,4.99,1.20,"full_sun","easy",True),
    ("Sunflower Seeds",7,3.99,1.00,"full_sun","easy",True),
    ("Wildflower Seed Mix",7,6.99,2.00,"full_sun","easy",True),
    ("Tomato Seeds (Heirloom)",7,4.99,1.30,"full_sun","moderate",True),
]

products = []
start2 = datetime(2023,1,1)
for i, (name, cat, price, cost, light, diff, pet) in enumerate(product_catalog, start=1):
    created = start2 + timedelta(days=random.randint(0,400))
    products.append((i, name, cat, price, cost, random.randint(0,300), light, diff, pet, True, created.date()))

def season_for(d):
    m = d.month
    if m in (3,4,5): return "spring"
    if m in (6,7,8): return "summer"
    if m in (9,10,11): return "fall"
    return "winter"

# ---------------- ORDERS + ORDER ITEMS ----------------
orders = []
order_items = []
payments = []
statuses = ["completed"]*82 + ["cancelled"]*5 + ["returned"]*8 + ["pending"]*5  # slightly higher returns (plants can arrive damaged)
payment_methods = ["credit_card","paypal","gift_card","bank_transfer"]

order_id = 1
item_id = 1
payment_id = 1
order_date_start = datetime(2024,1,1)
order_date_end = datetime(2025,12,31)

# Seasonality weight: spring/summer months get more orders (growing season)
def month_weight(month):
    weights = {1:0.6,2:0.7,3:1.3,4:1.6,5:1.7,6:1.4,7:1.1,8:1.0,9:1.1,10:0.9,11:0.7,12:0.9}
    return weights[month]

all_days = []
d = order_date_start
while d <= order_date_end:
    all_days.append(d)
    d += timedelta(days=1)
day_weights = [month_weight(d.month) for d in all_days]

for _ in range(550):
    cust = random.choice(customers)
    odate_day = random.choices(all_days, weights=day_weights, k=1)[0]
    odate = odate_day + timedelta(hours=random.randint(0,23), minutes=random.randint(0,59))
    status = random.choice(statuses)
    city, state, country = random.choice(cities_states_countries)
    n_items = random.randint(1,4)
    chosen_products = random.sample(products, n_items)
    order_total = 0
    line_items = []
    for p in chosen_products:
        qty = random.randint(1,3)
        price = p[3]
        line_items.append((order_id, p[0], qty, price))
        order_total += qty * float(price)
    discount = round(order_total * random.choice([0,0,0,0.05,0.1,0.15]), 2)
    orders.append((order_id, cust[0], odate, status, city, country, discount, season_for(odate)))
    for li in line_items:
        order_items.append((item_id,) + li)
        item_id += 1
    if status in ("completed","returned"):
        pay_amount = round(order_total - discount, 2)
        pay_date = odate + timedelta(hours=random.randint(0,5))
        payments.append((payment_id, order_id, random.choice(payment_methods), pay_date, pay_amount))
        payment_id += 1
    order_id += 1

# ---------------- REVIEWS ----------------
reviews = []
review_id = 1
review_texts_alive = [
    "Arrived healthy and has been thriving!", "Beautiful plant, well packaged.",
    "Growing new leaves already, very happy.", "Exactly as described, great quality.",
    "My favorite plant in the collection now.", "Perfect size and very healthy roots."
]
review_texts_struggled = [
    "Arrived a bit wilted but recovered after a week.", "Lost a few leaves in shipping but pulled through.",
    "Took some extra care but it's doing okay now.",
]
review_texts_died = [
    "Sadly it didn't survive shipping.", "Arrived damaged and didn't make it.",
    "Followed care instructions but it didn't survive.",
]
review_texts_hardgood = [
    "Good quality, does the job.", "Sturdy and looks great.", "Exactly what I needed.",
    "A bit smaller than expected but works fine.", "Great value for the price.",
]

plant_category_ids = {1,2,3,8,9}

for _ in range(320):
    cust = random.choice(customers)
    prod = random.choice(products)
    rdate = order_date_start + timedelta(days=random.randint(0, (order_date_end-order_date_start).days))
    is_plant = prod[2] in plant_category_ids
    if is_plant:
        outcome = random.choices(["alive","struggled","died"], weights=[75,15,10])[0]
        if outcome == "alive":
            rating = random.choices([4,5], weights=[4,6])[0]
            survived = True
            text = random.choice(review_texts_alive)
        elif outcome == "struggled":
            rating = random.choices([3,4], weights=[6,4])[0]
            survived = True
            text = random.choice(review_texts_struggled)
        else:
            rating = random.choices([1,2], weights=[6,4])[0]
            survived = False
            text = random.choice(review_texts_died)
    else:
        rating = random.choices([2,3,4,5], weights=[5,15,40,40])[0]
        survived = None
        text = random.choice(review_texts_hardgood)
    reviews.append((review_id, prod[0], cust[0], rating, survived, rdate.date(), text))
    review_id += 1

# ---------------- WRITE SQL ----------------
def sql_str(v):
    if v is None:
        return "NULL"
    if isinstance(v, bool):
        return "TRUE" if v else "FALSE"
    if isinstance(v, (int, float)):
        return str(v)
    return "'" + str(v).replace("'", "''") + "'"

with open("02_seed_data.sql", "w") as f:
    f.write("-- ============================================================\n")
    f.write("-- PLANT SHOP E-COMMERCE SQL PROJECT — SAMPLE DATA\n")
    f.write("-- ============================================================\n\n")

    f.write("INSERT INTO categories (category_id, category_name, parent_category_id) VALUES\n")
    f.write(",\n".join(f"({c[0]}, {sql_str(c[1])}, {sql_str(c[2])})" for c in categories) + ";\n\n")

    f.write("INSERT INTO customers (customer_id, first_name, last_name, email, city, state, country, signup_date, customer_segment) VALUES\n")
    f.write(",\n".join(f"({sql_str(c[0])}, {sql_str(c[1])}, {sql_str(c[2])}, {sql_str(c[3])}, {sql_str(c[4])}, {sql_str(c[5])}, {sql_str(c[6])}, {sql_str(c[7])}, {sql_str(c[8])})" for c in customers) + ";\n\n")

    f.write("INSERT INTO products (product_id, product_name, category_id, unit_price, unit_cost, stock_quantity, light_requirement, difficulty_level, pet_safe, is_active, created_at) VALUES\n")
    f.write(",\n".join(f"({sql_str(p[0])}, {sql_str(p[1])}, {sql_str(p[2])}, {sql_str(p[3])}, {sql_str(p[4])}, {sql_str(p[5])}, {sql_str(p[6])}, {sql_str(p[7])}, {sql_str(p[8])}, {sql_str(p[9])}, {sql_str(p[10])})" for p in products) + ";\n\n")

    f.write("INSERT INTO orders (order_id, customer_id, order_date, order_status, shipping_city, shipping_country, discount_amount, season) VALUES\n")
    f.write(",\n".join(f"({sql_str(o[0])}, {sql_str(o[1])}, {sql_str(o[2])}, {sql_str(o[3])}, {sql_str(o[4])}, {sql_str(o[5])}, {sql_str(o[6])}, {sql_str(o[7])})" for o in orders) + ";\n\n")

    f.write("INSERT INTO order_items (order_item_id, order_id, product_id, quantity, unit_price) VALUES\n")
    f.write(",\n".join(f"({sql_str(i[0])}, {sql_str(i[1])}, {sql_str(i[2])}, {sql_str(i[3])}, {sql_str(i[4])})" for i in order_items) + ";\n\n")

    f.write("INSERT INTO payments (payment_id, order_id, payment_method, payment_date, amount) VALUES\n")
    f.write(",\n".join(f"({sql_str(p[0])}, {sql_str(p[1])}, {sql_str(p[2])}, {sql_str(p[3])}, {sql_str(p[4])})" for p in payments) + ";\n\n")

    f.write("INSERT INTO reviews (review_id, product_id, customer_id, rating, plant_survived, review_date, review_text) VALUES\n")
    f.write(",\n".join(f"({sql_str(r[0])}, {sql_str(r[1])}, {sql_str(r[2])}, {sql_str(r[3])}, {sql_str(r[4])}, {sql_str(r[5])}, {sql_str(r[6])})" for r in reviews) + ";\n\n")

print("Generated:")
print(f"  {len(categories)} categories")
print(f"  {len(customers)} customers")
print(f"  {len(products)} products")
print(f"  {len(orders)} orders")
print(f"  {len(order_items)} order_items")
print(f"  {len(payments)} payments")
print(f"  {len(reviews)} reviews")
