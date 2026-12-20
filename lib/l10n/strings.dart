/// Simple two-language strings (mn / en). Use S.t('key').
/// S.lang is changed through LocaleProvider, which notifies the UI.
class S {
  static String lang = 'mn';

  static String t(String key, [Map<String, Object>? args]) {
    var s = (_data[key]?[lang]) ?? (_data[key]?['mn']) ?? key;
    args?.forEach((k, v) => s = s.replaceAll('{$k}', '$v'));
    return s;
  }

  static const Map<String, Map<String, String>> _data = {
    // common
    'cm': {'mn': 'см', 'en': 'cm'},
    'remove': {'mn': 'Хасах', 'en': 'Remove'},
    'added_to_cart': {'mn': 'Сагсанд нэмэгдлээ', 'en': 'Added to cart'},
    'add_to_cart': {'mn': 'Сагсанд нэмэх', 'en': 'Add to cart'},
    'cart': {'mn': 'Сагс', 'en': 'Cart'},
    'logout': {'mn': 'Гарах', 'en': 'Log out'},
    // login
    'tagline': {
      'mn': 'Өндөр, зайд тохирсон ширээ',
      'en': 'The desk that fits your height and space'
    },
    'welcome': {'mn': 'Тавтай морил', 'en': 'Welcome back'},
    'new_account': {'mn': 'Шинэ бүртгэл', 'en': 'New account'},
    'name': {'mn': 'Нэр', 'en': 'Name'},
    'email': {'mn': 'И-мэйл', 'en': 'Email'},
    'password': {'mn': 'Нууц үг', 'en': 'Password'},
    'password_again': {'mn': 'Нууц үг давтах', 'en': 'Repeat password'},
    'show': {'mn': 'Харуулах', 'en': 'Show'},
    'hide': {'mn': 'Нуух', 'en': 'Hide'},
    'forgot': {'mn': 'Нууц үгээ мартсан уу?', 'en': 'Forgot password?'},
    'login': {'mn': 'Нэвтрэх', 'en': 'Log in'},
    'register': {'mn': 'Бүртгүүлэх', 'en': 'Sign up'},
    'have_account': {
      'mn': 'Бүртгэлтэй юу? Нэвтрэх',
      'en': 'Have an account? Log in'
    },
    'create_account': {
      'mn': 'Шинээр бүртгүүлэх',
      'en': 'Create a new account'
    },
    'reset_need_email': {
      'mn': 'Нууц үг сэргээхийн тулд эхлээд и-мэйлээ зөв оруулна уу',
      'en': 'Enter a valid email first to reset your password'
    },
    'reset_sent': {
      'mn': 'Нууц үг сэргээх холбоосыг {email} руу илгээлээ',
      'en': 'Password reset link sent to {email}'
    },
    'generic_error': {
      'mn': 'Алдаа гарлаа. Дахин оролдоно уу',
      'en': 'Something went wrong. Please try again'
    },
    // validators
    'v_name_empty': {'mn': 'Нэрээ оруулна уу', 'en': 'Enter your name'},
    'v_name_short': {'mn': 'Нэр хэт богино байна', 'en': 'Name is too short'},
    'v_email_empty': {'mn': 'И-мэйлээ оруулна уу', 'en': 'Enter your email'},
    'v_email_bad': {
      'mn': 'И-мэйл хаяг буруу байна',
      'en': 'Email address is not valid'
    },
    'v_pass_empty': {'mn': 'Нууц үгээ оруулна уу', 'en': 'Enter your password'},
    'v_pass_short': {
      'mn': 'Нууц үг дор хаяж 6 тэмдэгт байна',
      'en': 'Password must be at least 6 characters'
    },
    'v_pass2_empty': {
      'mn': 'Нууц үгээ давтан оруулна уу',
      'en': 'Repeat your password'
    },
    'v_pass_mismatch': {
      'mn': 'Нууц үг таарахгүй байна',
      'en': 'Passwords do not match'
    },
    // auth errors
    'e_credential': {
      'mn': 'И-мэйл эсвэл нууц үг буруу байна',
      'en': 'Email or password is incorrect'
    },
    'e_email_in_use': {
      'mn': 'Энэ и-мэйлээр бүртгэл үүссэн байна',
      'en': 'An account with this email already exists'
    },
    'e_weak': {
      'mn': 'Нууц үг хэт сул байна (6+ тэмдэгт)',
      'en': 'Password is too weak (6+ characters)'
    },
    'e_disabled': {
      'mn': 'Энэ бүртгэл хаагдсан байна',
      'en': 'This account has been disabled'
    },
    'e_too_many': {
      'mn': 'Хэт олон оролдлого. Түр хүлээгээд дахин оролдоно уу',
      'en': 'Too many attempts. Please wait and try again'
    },
    'e_network': {
      'mn': 'Интернэт холболтоо шалгана уу',
      'en': 'Check your internet connection'
    },
    'e_not_allowed': {
      'mn': 'Нэвтрэх энэ төрөл идэвхгүй байна',
      'en': 'This sign-in method is not enabled'
    },
    'e_unknown': {
      'mn': 'Алдаа гарлаа. Дахин оролдоно уу ({code})',
      'en': 'Something went wrong. Please try again ({code})'
    },
    // home
    'hello': {'mn': 'Сайн уу,', 'en': 'Hello,'},
    'friend': {'mn': 'найз минь', 'en': 'friend'},
    'home_sub': {
      'mn': 'Өндөр, зайдаа тохирсон ширээгээ олъё.',
      'en': 'Let us find a desk that fits your height and space.'
    },
    'find_my_desk': {
      'mn': 'Надад тохирох ширээ олох',
      'en': 'Find my desk'
    },
    'find_my_desk_sub': {
      'mn': 'Өндөр, зайгаа оруулаад санал аваарай',
      'en': 'Enter your height and space to get suggestions'
    },
    'start': {'mn': 'Эхлэх', 'en': 'Start'},
    'catalog': {'mn': 'Каталог', 'en': 'Catalog'},
    'all_desks': {'mn': 'Бүх ширээ', 'en': 'All desks'},
    'orders_tile': {'mn': 'Захиалгууд', 'en': 'Orders'},
    'my_history': {'mn': 'Миний түүх', 'en': 'My history'},
    'cart_empty_short': {'mn': 'Сагс хоосон байна', 'en': 'Your cart is empty'},
    'cart_n_items': {
      'mn': 'Сагсанд {n} бүтээгдэхүүн',
      'en': '{n} item(s) in cart'
    },
    'admin_mode': {
      'mn': 'Админ горим (админ дэлгэцүүдийг энд нэмнэ)',
      'en': 'Admin mode (admin screens will be added here)'
    },
    // recommend
    'rec_title': {'mn': 'Надад тохирох ширээ', 'en': 'Find my desk'},
    'my_height': {'mn': 'Миний өндөр', 'en': 'My height'},
    'space_width': {'mn': 'Зайн өргөн', 'en': 'Space width'},
    'space_depth': {'mn': 'Зайн гүн', 'en': 'Space depth'},
    'recommend_btn': {'mn': 'Санал болгох', 'en': 'Recommend'},
    'rec_input_error': {
      'mn': 'Өндөр, өргөн, гүнийг зөв оруулна уу.',
      'en': 'Enter a valid height, width and depth.'
    },
    'rec_none': {
      'mn': 'Таны зайд багтах бэлэн ширээ олдсонгүй. Захиалгаар хийлгэх боломжтой.',
      'en': 'No ready-made desk fits your space. A custom order is possible.'
    },
    'rec_fits': {
      'mn': 'Таны зайд багтах ширээ',
      'en': 'Desks that fit your space'
    },
    'best_fit': {'mn': 'Хамгийн тохиромжтой', 'en': 'Best fit'},
    'ruler_title': {
      'mn': 'Таны ширээний зөвлөмжит өндөр',
      'en': 'Recommended desk height for you'
    },
    // catalog
    'catalog_load_error': {
      'mn': 'Каталогийг уншиж чадсангүй: {e}',
      'en': 'Could not load the catalog: {e}'
    },
    'catalog_empty': {
      'mn': 'Каталог хоосон байна. Ширээ нэмэгдсэний дараа энд харагдана.',
      'en': 'The catalog is empty. Desks will appear here once added.'
    },
    'n_desks': {'mn': '{n} ширээ', 'en': '{n} desk(s)'},
    'catalog_search': {
      'mn': 'Ширээний нэрээр хайх',
      'en': 'Search desks by name',
    },
    'clear_search': {'mn': 'Хайлт арилгах', 'en': 'Clear search'},
    'adm_search_products': {'mn': 'Нэр, материал, тайлбараар хайх', 'en': 'Search by name, material or description'},
    'adm_search_orders': {'mn': 'Захиалга, хэрэглэгч, хаяг, бараа, төлөвөөр хайх', 'en': 'Search by order, customer, address, item or status'},
    'adm_search_materials': {'mn': 'Материал хайх', 'en': 'Search materials'},
    'adm_no_results': {'mn': 'Хайлтад тохирох зүйл олдсонгүй', 'en': 'Nothing matches your search'},
    'adm_results': {'mn': '{shown} / {total} илэрц', 'en': '{shown} of {total} shown'},
    'all_materials': {'mn': 'Бүх материал', 'en': 'All materials'},
    'catalog_results': {
      'mn': '{shown} / {total} ширээ',
      'en': '{shown} of {total} desks',
    },
    'sort_by': {'mn': 'Эрэмбэлэх', 'en': 'Sort by'},
    'sort_default': {'mn': 'Анхны дараалал', 'en': 'Default order'},
    'price_low_high': {'mn': 'Үнэ: багаас их', 'en': 'Price: low to high'},
    'price_high_low': {'mn': 'Үнэ: ихээс бага', 'en': 'Price: high to low'},
    'catalog_no_results': {
      'mn': 'Тохирох ширээ олдсонгүй. Хайлт эсвэл шүүлтүүрээ өөрчилнө үү.',
      'en': 'No desks match. Change your search or filter.',
    },
    // product card
    'size_height': {
      'mn': '{w}×{d} см, өндөр {min}–{max} см',
      'en': '{w}×{d} cm, height {min}–{max} cm'
    },
    // cart
    'cart_empty': {
      'mn': 'Сагс хоосон байна. Каталогоос ширээ нэмнэ үү.',
      'en': 'Your cart is empty. Add a desk from the catalog.'
    },
    'total': {'mn': 'Нийт дүн', 'en': 'Total'},
    'address': {'mn': 'Хүргэлтийн хаяг', 'en': 'Delivery address'},
    'address_required': {
      'mn': 'Хүргэлтийн хаягаа оруулна уу',
      'en': 'Enter your delivery address'
    },
    'place_order': {'mn': 'Захиалга өгөх', 'en': 'Place order'},
    'order_ok': {
      'mn': 'Захиалга амжилттай бүртгэгдлээ',
      'en': 'Order placed successfully'
    },
    'order_fail': {
      'mn': 'Захиалга илгээж чадсангүй: {e}',
      'en': 'Could not place the order: {e}'
    },
    // orders
    'my_orders': {'mn': 'Миний захиалгууд', 'en': 'My orders'},
    'orders_load_error': {
      'mn': 'Захиалгыг уншиж чадсангүй: {e}',
      'en': 'Could not load orders: {e}'
    },
    'orders_empty': {
      'mn': 'Захиалга одоогоор алга. Сагснаасаа захиалга өгнө үү.',
      'en': 'No orders yet. Place an order from your cart.'
    },
    'status_new': {'mn': 'Шинэ', 'en': 'New'},
    'sending': {'mn': 'Илгээж байна...', 'en': 'Sending...'},
    'address_line': {'mn': 'Хаяг: {a}', 'en': 'Address: {a}'},
    // product details
    'product_details': {'mn': 'Ширээний дэлгэрэнгүй', 'en': 'Product details'},
    'product_description': {'mn': 'Тайлбар', 'en': 'Description'},
    'product_specifications': {'mn': 'Үзүүлэлт', 'en': 'Specifications'},
    'product_width': {'mn': 'Өргөн', 'en': 'Width'},
    'product_depth': {'mn': 'Гүн', 'en': 'Depth'},
    'product_height_range': {'mn': 'Өндрийн тохируулга', 'en': 'Height range'},
    'product_material': {'mn': 'Материал', 'en': 'Material'},
    'product_stock': {'mn': 'Үлдэгдэл', 'en': 'Stock'},
    'product_no_description': {
      'mn': 'Энэ ширээний тайлбар оруулаагүй байна.',
      'en': 'No description has been added for this desk.',
    },
    'product_no_material': {'mn': 'Тодорхойгүй', 'en': 'Not specified'},
    'product_stock_count': {'mn': '{n} ширхэг', 'en': '{n} available'},
    'product_out_of_stock': {'mn': 'Дууссан', 'en': 'Out of stock'},
    // profile
    'profile_title': {'mn': 'Миний профайл', 'en': 'My profile'},
    'profile_details': {'mn': 'Хувийн мэдээлэл', 'en': 'Profile details'},
    'profile_fit_details': {'mn': 'Хэмжээний мэдээлэл', 'en': 'Fit measurements'},
    'profile_save': {'mn': 'Өөрчлөлт хадгалах', 'en': 'Save changes'},
    'profile_saving': {'mn': 'Хадгалж байна...', 'en': 'Saving...'},
    'profile_saved': {'mn': 'Профайлын мэдээлэл шинэчлэгдлээ.', 'en': 'Profile updated successfully.'},
    'profile_save_error': {'mn': 'Мэдээлэл хадгалж чадсангүй: {e}', 'en': 'Could not save profile: {e}'},
    'profile_name_required': {'mn': 'Нэрээ оруулна уу.', 'en': 'Enter your name.'},
    'profile_name_short': {'mn': 'Нэр дор хаяж 2 тэмдэгт байна.', 'en': 'Name must be at least 2 characters.'},
    'profile_number_invalid': {'mn': 'Зөв тоо оруулна уу.', 'en': 'Enter a valid number.'},
    'profile_height_range': {'mn': 'Өндөр 80–230 см-ийн хооронд байна.', 'en': 'Height must be between 80 and 230 cm.'},
    'profile_space_range': {'mn': 'Хэмжээ 1–1000 см-ийн хооронд байна.', 'en': 'Measurement must be between 1 and 1000 cm.'},
    'profile_optional': {'mn': 'Заавал биш', 'en': 'Optional'},
    'profile_email_note': {'mn': 'И-мэйл хаягийг энэ хэсгээс өөрчлөх боломжгүй.', 'en': 'Email address cannot be changed here.'},
    // --- customizer / admin / order labels ---
    'increase_quantity': {'mn': 'Тоо нэмэх', 'en': 'Increase quantity'},
    'decrease_quantity': {'mn': 'Тоо хасах', 'en': 'Decrease quantity'},
    'status_confirmed': {'mn': 'Баталгаажсан', 'en': 'Confirmed'},
    'status_shipped': {'mn': 'Хүргэлтэд гарсан', 'en': 'Shipped'},
    'status_delivered': {'mn': 'Хүргэгдсэн', 'en': 'Delivered'},
    'status_cancelled': {'mn': 'Цуцлагдсан', 'en': 'Cancelled'},
    'status_unknown': {'mn': 'Тодорхойгүй', 'en': 'Unknown'},
    'ord_item_default': {'mn': 'Бүтээгдэхүүн', 'en': 'Product'},
    'ord_width': {'mn': 'Өргөн', 'en': 'Width'},
    'ord_depth': {'mn': 'Гүн', 'en': 'Depth'},
    'ord_height': {'mn': 'Өндөр', 'en': 'Height'},
    'ord_material': {'mn': 'Материал', 'en': 'Material'},
    'ord_colour': {'mn': 'Өнгө', 'en': 'Colour'},
    'ord_coloured': {'mn': 'өнгөтэй', 'en': 'coloured'},
    'ord_err_not_found': {'mn': 'Захиалга олдсонгүй.', 'en': 'Order not found.'},
    'ord_err_back_to_new': {'mn': 'Үлдэгдэл хасагдсан захиалгыг «Шинэ» төлөвт буцаах боломжгүй. Цуцлах сонголтыг ашиглана уу.', 'en': 'An order whose stock was already deducted cannot go back to "New". Cancel it instead.'},
    'cart_max_stock': {'mn': 'Үлдэгдэл хүрэлцэхгүй тул нэмэх боломжгүй.', 'en': 'No more stock available for this item.'},
    'ord_cancel': {'mn': 'Захиалга цуцлах', 'en': 'Cancel order'},
    'ord_cancel_title': {'mn': 'Захиалгыг цуцлах уу?', 'en': 'Cancel this order?'},
    'ord_cancel_body': {'mn': 'Энэ үйлдлийг буцаах боломжгүй. Захиалгыг зөвхөн «Шинэ» төлөвтэй үед цуцалж болно.', 'en': 'This cannot be undone. An order can only be cancelled while it is still "New".'},
    'ord_keep': {'mn': 'Үгүй, үлдээх', 'en': 'No, keep it'},
    'ord_cancel_yes': {'mn': 'Тийм, цуцлах', 'en': 'Yes, cancel'},
    'ord_cancelled_ok': {'mn': 'Захиалга цуцлагдлаа', 'en': 'Order cancelled'},
    'ord_cancel_denied': {'mn': 'Захиалга баталгаажсан тул цуцлах боломжгүй. Дэлгүүртэй холбогдоно уу.', 'en': 'This order has already been confirmed and can no longer be cancelled. Please contact the shop.'},
    'ord_cancel_fail': {'mn': 'Цуцалж чадсангүй: {e}', 'en': 'Could not cancel: {e}'},
    'ord_err_product_missing': {'mn': '{name}: бүтээгдэхүүн олдсонгүй. Захиалгын төлөвийг шинэчилсэнгүй.', 'en': '{name}: product not found. The order status was not changed.'},
    'ord_err_stock': {'mn': '{name}: үлдэгдэл хүрэлцэхгүй (байгаа: {have}, захиалсан: {want}). Захиалгын төлөвийг шинэчилсэнгүй.', 'en': '{name}: not enough stock (available: {have}, ordered: {want}). The order status was not changed.'},
    'profile_not_found': {'mn': 'Хэрэглэгчийн мэдээлэл олдсонгүй.', 'en': 'User profile not found.'},
    'adm_no_access': {'mn': 'Энэ хэсэгт хандах эрхгүй байна.', 'en': 'You do not have access to this section.'},
    'adm_cancel': {'mn': 'Болих', 'en': 'Cancel'},
    'adm_delete': {'mn': 'Устгах', 'en': 'Delete'},
    'adm_edit': {'mn': 'Засах', 'en': 'Edit'},
    'adm_save': {'mn': 'Хадгалах', 'en': 'Save'},
    'adm_add': {'mn': 'Нэмэх', 'en': 'Add'},
    'adm_save_failed': {'mn': 'Хадгалж чадсангүй: {e}', 'en': 'Could not save: {e}'},
    'adm_delete_failed': {'mn': 'Устгаж чадсангүй: {e}', 'en': 'Could not delete: {e}'},
    'adm_title': {'mn': 'Админ удирдлага', 'en': 'Admin'},
    'adm_home_title': {'mn': 'DeskFit системийн удирдлага', 'en': 'DeskFit management'},
    'adm_home_sub': {'mn': 'Бүтээгдэхүүн, захиалга болон захиалгат ширээний үнийг удирдана.', 'en': 'Manage products, orders and custom desk pricing.'},
    'adm_home_tile_sub': {'mn': 'Бүтээгдэхүүн, захиалга, үнийн тохиргоо', 'en': 'Products, orders, pricing'},
    'adm_products': {'mn': 'Бүтээгдэхүүн', 'en': 'Products'},
    'adm_products_sub': {'mn': 'Нэмэх, засах, устгах', 'en': 'Add, edit, delete'},
    'adm_orders': {'mn': 'Захиалгууд', 'en': 'Orders'},
    'adm_orders_sub': {'mn': 'Бүх захиалгыг харах, төлөв өөрчлөх', 'en': 'View all orders and change their status'},
    'adm_pricing': {'mn': 'Үнийн тохиргоо', 'en': 'Pricing'},
    'adm_pricing_sub': {'mn': 'Хэмжээ болон материалын үнийг засах', 'en': 'Edit size and material prices'},
    'adm_orders_title': {'mn': 'Захиалга удирдах', 'en': 'Manage orders'},
    'adm_status_updated': {'mn': 'Захиалгын төлөв шинэчлэгдлээ.', 'en': 'Order status updated.'},
    'adm_status_failed': {'mn': 'Төлөв шинэчилж чадсангүй: {e}', 'en': 'Could not update status: {e}'},
    'adm_date_pending': {'mn': 'Огноо бүртгэгдэж байна...', 'en': 'Saving date...'},
    'adm_no_orders': {'mn': 'Захиалга одоогоор алга.', 'en': 'No orders yet.'},
    'adm_customer': {'mn': 'Захиалагч: {u}', 'en': 'Customer: {u}'},
    'adm_status_label': {'mn': 'Төлөв:', 'en': 'Status:'},
    'adm_price_rules': {'mn': 'Хэмжээний үнийн тохиргоо', 'en': 'Size pricing'},
    'adm_base_w': {'mn': 'Суурь өргөн (см)', 'en': 'Base width (cm)'},
    'adm_base_d': {'mn': 'Суурь гүн (см)', 'en': 'Base depth (cm)'},
    'adm_per_w': {'mn': 'Өргөний 1 см тутмын үнэ (₮)', 'en': 'Price per extra cm of width (₮)'},
    'adm_per_d': {'mn': 'Гүний 1 см тутмын үнэ (₮)', 'en': 'Price per extra cm of depth (₮)'},
    'adm_color': {'mn': 'Өнгөний нэмэгдэл (₮)', 'en': 'Colour surcharge (₮)'},
    'adm_materials': {'mn': 'Материалын үнэ', 'en': 'Material prices'},
    'adm_no_materials': {'mn': 'Материал нэмэгдээгүй байна.', 'en': 'No materials yet.'},
    'adm_price_field': {'mn': 'Үнэ (₮)', 'en': 'Price (₮)'},
    'adm_add_material': {'mn': 'Материал нэмэх', 'en': 'Add material'},
    'adm_material_name': {'mn': 'Материалын нэр', 'en': 'Material name'},
    'adm_material_invalid': {'mn': 'Нэр давхцаагүй, зөв үнэ оруулна уу.', 'en': 'Enter a unique name and a valid price.'},
    'adm_rename_material': {'mn': 'Материалын нэр өөрчлөх', 'en': 'Rename material'},
    'adm_new_name': {'mn': 'Шинэ нэр', 'en': 'New name'},
    'adm_material_exists': {'mn': 'Ийм нэртэй материал байна.', 'en': 'A material with this name exists.'},
    'adm_pricing_saved': {'mn': 'Үнийн тохиргоо хадгалагдлаа.', 'en': 'Pricing saved.'},
    'adm_pricing_load_error': {'mn': 'Үнийн тохиргоо уншиж чадсангүй: {e}', 'en': 'Could not load pricing: {e}'},
    'adm_rename': {'mn': 'Нэр өөрчлөх', 'en': 'Rename'},
    'adm_saving': {'mn': 'Хадгалж байна...', 'en': 'Saving...'},
    'adm_save_changes': {'mn': 'Өөрчлөлт хадгалах', 'en': 'Save changes'},
    'adm_num_invalid': {'mn': '0-ээс багагүй зөв тоо оруулна уу.', 'en': 'Enter a valid number, 0 or more.'},
    'adm_manage_products': {'mn': 'Бүтээгдэхүүн удирдах', 'en': 'Manage products'},
    'adm_product_added': {'mn': 'Бүтээгдэхүүн нэмэгдлээ.', 'en': 'Product added.'},
    'adm_changes_saved': {'mn': 'Өөрчлөлт хадгалагдлаа.', 'en': 'Changes saved.'},
    'adm_delete_title': {'mn': 'Бүтээгдэхүүн устгах уу?', 'en': 'Delete this product?'},
    'adm_delete_body': {'mn': '"{name}" бүтээгдэхүүнийг устгах гэж байна.', 'en': 'You are about to delete "{name}".'},
    'adm_product_deleted': {'mn': 'Бүтээгдэхүүн устгагдлаа.', 'en': 'Product deleted.'},
    'adm_products_load_error': {'mn': 'Бүтээгдэхүүн уншиж чадсангүй: {e}', 'en': 'Could not load products: {e}'},
    'adm_no_products': {'mn': 'Бүтээгдэхүүн одоогоор алга.', 'en': 'No products yet.'},
    'adm_add_product': {'mn': 'Бүтээгдэхүүн нэмэх', 'en': 'Add product'},
    'adm_stock_line': {'mn': '{price} · Үлдэгдэл: {n}', 'en': '{price} · In stock: {n}'},
    'adm_new_product': {'mn': 'Шинэ бүтээгдэхүүн', 'en': 'New product'},
    'adm_edit_product': {'mn': 'Бүтээгдэхүүн засах', 'en': 'Edit product'},
    'f_desc': {'mn': 'Тайлбар', 'en': 'Description'},
    'f_width': {'mn': 'Өргөн (см)', 'en': 'Width (cm)'},
    'f_depth': {'mn': 'Гүн (см)', 'en': 'Depth (cm)'},
    'f_min_h': {'mn': 'Хамгийн бага өндөр (см)', 'en': 'Min height (cm)'},
    'f_max_h': {'mn': 'Хамгийн их өндөр (см)', 'en': 'Max height (cm)'},
    'f_material': {'mn': 'Материал', 'en': 'Material'},
    'f_stock': {'mn': 'Үлдэгдэл (ширхэг)', 'en': 'Stock (pieces)'},
    'f_images': {'mn': 'Зургийн URL (мөр бүрт нэг URL)', 'en': 'Image URLs (one per line)'},
    'adm_upload_photos': {'mn': 'Зураг оруулах', 'en': 'Upload photos'},
    'adm_uploading': {'mn': 'Зураг оруулж байна…', 'en': 'Uploading photos…'},
    'adm_upload_failed': {'mn': 'Зураг оруулж чадсангүй: {e}', 'en': 'Could not upload photo: {e}'},
    'adm_upload_too_big': {'mn': '{name} хэт том байна, жижиг зураг сонгоно уу', 'en': '{name} is too large, please pick a smaller photo'},
    'adm_photos_hint': {'mn': 'Зураг оруулах эсвэл доор URL буулгана уу', 'en': 'Upload photos or paste image URLs below'},
    'adm_required': {'mn': 'Заавал бөглөнө үү.', 'en': 'Required.'},
    'adm_enter_value': {'mn': 'Утга оруулна уу.', 'en': 'Enter a value.'},
    'adm_max_lt_min': {'mn': 'Дээд өндөр нь доод өндрөөс бага байж болохгүй.', 'en': 'Max height cannot be below min height.'},
    'cz_tile': {'mn': 'Захиалгат ширээ', 'en': 'Custom desk'},
    'cz_tile_sub': {'mn': 'Өөрийн хэмжээгээр', 'en': 'Your own size'},
    'cz_title': {'mn': 'Захиалгат ширээ', 'en': 'Custom desk'},
    'cz_width': {'mn': 'Өргөн', 'en': 'Width'},
    'cz_depth': {'mn': 'Гүн', 'en': 'Depth'},
    'cz_height': {'mn': 'Өндөр', 'en': 'Height'},
    'cz_material': {'mn': 'Материал', 'en': 'Material'},
    'cz_colored': {'mn': 'Өнгө оруулах', 'en': 'Coloured finish'},
    'cz_colored_sub': {'mn': 'Нэмэлт төлбөртэй: +{p}', 'en': 'Surcharge: +{p}'},
    'cz_price': {'mn': 'Тооцоолсон үнэ', 'en': 'Estimated price'},
    'cz_add': {'mn': 'Сагсанд нэмэх', 'en': 'Add to cart'},
    'cz_default_note': {'mn': 'Үнийн дүрмийг админ тохируулаагүй тул түр үнэ ашиглаж байна.', 'en': 'Pricing has not been set by an admin, so placeholder prices are used.'},
    'cz_height_note': {'mn': 'Өндөр нь үнэд нөлөөлөхгүй. Таны өндрөөс санал болгосон утга.', 'en': 'Height does not affect the price. Suggested from your height.'},
    'cz_load_error': {'mn': 'Үнийн мэдээлэл уншиж чадсангүй: {e}', 'en': 'Could not load pricing: {e}'},
    'cz_desk_name': {'mn': 'Захиалгат ширээ', 'en': 'Custom desk'},
    'cz_rec_cta': {'mn': 'Захиалгат ширээ захиалах', 'en': 'Order a custom desk'},
    'retry': {'mn': 'Дахин оролдох', 'en': 'Try again'},
    'profile_load_error': {'mn': 'Профайл ачаалж чадсангүй: {e}', 'en': 'Could not load your profile: {e}'},
    'profile_location': {'mn': 'Байршил / хүргэлтийн хаяг', 'en': 'Location / delivery address'},
    'profile_location_note': {'mn': 'Захиалга өгөхөд хаяг автоматаар бөглөгдөнө.', 'en': 'Used to fill in your address at checkout.'},
    'profile_location_long': {'mn': 'Хаяг хэт урт байна (200 хүртэл тэмдэгт).', 'en': 'Location is too long (max 200 characters).'},
    'loc_use_current': {'mn': 'Миний байршлыг ашиглах', 'en': 'Use my current location'},
    'loc_locating': {'mn': 'Байршил тодорхойлж байна...', 'en': 'Locating...'},
    'loc_clear': {'mn': 'Тэмдэг арилгах', 'en': 'Clear pin'},
    'loc_tap_hint': {'mn': 'Газрын зураг дээр дарж тэмдэг тавина уу', 'en': 'Tap the map to place a pin'},
    'loc_coords': {'mn': 'Хадгалах байршил: {c}', 'en': 'Pin location: {c}'},
    'loc_service_off': {'mn': 'Төхөөрөмжийн байршлын үйлчилгээ унтраастай байна', 'en': 'Location services are turned off'},
    'loc_denied': {'mn': 'Байршил ашиглах зөвшөөрөл өгөөгүй байна', 'en': 'Location permission was denied'},
    'loc_denied_forever': {'mn': 'Байршлын зөвшөөрөл хаагдсан. Хөтчийн тохиргооноос нээнэ үү', 'en': 'Location permission is blocked. Enable it in the browser or app settings'},
    'loc_failed': {'mn': 'Байршил олж чадсангүй: {e}', 'en': 'Could not get your location: {e}'},
    'loc_copy_link': {'mn': 'Холбоос хуулах', 'en': 'Copy map link'},
    'loc_link_copied': {'mn': 'Газрын зургийн холбоос хуулагдлаа', 'en': 'Map link copied'},
  };
}
