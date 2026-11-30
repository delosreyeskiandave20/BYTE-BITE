// Filipino (fil) and Cebuano (ceb) for the app's screens, keyed by the
// English text. Part, brand and model names are not translated.
//
// A missing entry shows the English text. Placeholders like {query} are
// filled in by tr().

const translations = <String, Map<String, String>>{
  // ---- Navigation and common actions ----
  'Home': {'fil': 'Home', 'ceb': 'Home'},
  'Scan': {'fil': 'Scan', 'ceb': 'Scan'},
  'Shop': {'fil': 'Shop', 'ceb': 'Shop'},
  'Shops': {'fil': 'Mga Shop', 'ceb': 'Mga Shop'},
  'Search': {'fil': 'Hanapin', 'ceb': 'Pangita'},
  'Search parts': {'fil': 'Maghanap ng piyesa', 'ceb': 'Pangitag piyesa'},
  'Cancel': {'fil': 'Kanselahin', 'ceb': 'Kanselahon'},
  'Close': {'fil': 'Isara', 'ceb': 'Sirad-i'},
  'Done': {'fil': 'Tapos na', 'ceb': 'Human na'},
  'Add': {'fil': 'Idagdag', 'ceb': 'Idugang'},
  'Delete': {'fil': 'Burahin', 'ceb': 'Papasa'},
  'Remove': {'fil': 'Alisin', 'ceb': 'Kuhaa'},
  'Change': {'fil': 'Palitan', 'ceb': 'Ilisan'},
  'Upload': {'fil': 'I-upload', 'ceb': 'I-upload'},
  'Undo': {'fil': 'Ibalik', 'ceb': 'Ibalik'},
  'Try again': {'fil': 'Subukan ulit', 'ceb': 'Sulayi pag-usab'},
  'Retry': {'fil': 'Subukan ulit', 'ceb': 'Sulayi pag-usab'},
  'Message': {'fil': 'Mag-message', 'ceb': 'Mag-message'},
  'Buy': {'fil': 'Bilhin', 'ceb': 'Paliton'},
  'Custom': {'fil': 'Iba pa', 'ceb': 'Uban pa'},
  'Description': {'fil': 'Paglalarawan', 'ceb': 'Deskripsyon'},
  'Products': {'fil': 'Mga produkto', 'ceb': 'Mga produkto'},
  'Sizes': {'fil': 'Mga sukat', 'ceb': 'Mga sukod'},
  'Language': {'fil': 'Wika', 'ceb': 'Pinulongan'},
  'Choose a language': {
    'fil': 'Pumili ng wika',
    'ceb': 'Pagpili og pinulongan',
  },
  'Part names stay in English, as shops use them.': {
    'fil':
        'Nananatiling English ang pangalan ng mga piyesa, gaya ng gamit '
        'sa mga shop.',
    'ceb':
        'Magpabilin sa English ang ngalan sa mga piyesa, sama sa gamit '
        'sa mga shop.',
  },

  // ---- Welcome and Home ----
  'MOTORCYCLE PARTS FINDER': {
    'fil': 'PANGHANAP NG PIYESA NG MOTOR',
    'ceb': 'PANGITAANAN SA PIYESA SA MOTOR',
  },
  'Find parts that fit your motorcycle, check sizes and shop from local stores.':
      {
        'fil':
            'Hanapin ang piyesang kasya sa motor mo, alamin ang sukat, at '
            'bumili sa mga lokal na tindahan.',
        'ceb':
            'Pangitaa ang piyesa nga mohaum sa imong motor, susiha ang '
            'sukod, ug palit sa mga lokal nga tindahan.',
      },
  'Get started': {'fil': 'Magsimula', 'ceb': 'Magsugod'},
  'Browse parts': {
    'fil': 'Tingnan ang mga piyesa',
    'ceb': 'Tan-awa ang mga piyesa',
  },
  'Explore motorcycles': {
    'fil': 'Tingnan ang mga motor',
    'ceb': 'Tan-awa ang mga motor',
  },
  'View motorcycles': {
    'fil': 'Tingnan ang mga motor',
    'ceb': 'Tan-awa ang mga motor',
  },
  'Browse brands, models and variants with photos and videos.': {
    'fil': 'Tingnan ang mga brand, modelo at variant na may litrato at video.',
    'ceb':
        'Tan-awa ang mga brand, modelo ug variant nga adunay litrato ug '
        'video.',
  },
  'Motorcycle parts categories': {
    'fil': 'Mga kategorya ng piyesa ng motor',
    'ceb': 'Mga kategorya sa piyesa sa motor',
  },
  'Search the parts library': {
    'fil': 'Hanapin sa listahan ng piyesa',
    'ceb': 'Pangitaa sa listahan sa piyesa',
  },
  'Popular searches': {'fil': 'Madalas hanapin', 'ceb': 'Kanunay pangitaon'},
  'Engine': {'fil': 'Makina', 'ceb': 'Makina'},
  'Electrical': {'fil': 'Elektrikal', 'ceb': 'Elektrikal'},
  'Suspension': {'fil': 'Suspension', 'ceb': 'Suspension'},
  'Wheels & Tires': {'fil': 'Gulong at Goma', 'ceb': 'Ligid ug Goma'},
  'Body': {'fil': 'Body', 'ceb': 'Body'},
  'Accessories': {'fil': 'Mga Accessory', 'ceb': 'Mga Accessory'},
  'Maintenance': {'fil': 'Maintenance', 'ceb': 'Maintenance'},

  // ---- Offline / online mode ----
  'Offline mode': {'fil': 'Offline mode', 'ceb': 'Offline mode'},
  ' · Parts and specs still work': {
    'fil': ' · Gumagana pa rin ang piyesa at specs',
    'ceb': ' · Mogana gihapon ang piyesa ug specs',
  },
  'Back online': {'fil': 'Online na ulit', 'ceb': 'Online na usab'},
  ' · Loading the shop…': {
    'fil': ' · Nilo-load ang shop…',
    'ceb': ' · Gi-load ang shop…',
  },
  'Back online · Loading the shop…': {
    'fil': 'Online na ulit · Nilo-load ang shop…',
    'ceb': 'Online na usab · Gi-load ang shop…',
  },
  'The shop needs internet': {
    'fil': 'Kailangan ng internet ang shop',
    'ceb': 'Kinahanglan og internet ang shop',
  },
  'Live shops, stock and prices load from the internet. Connect to Wi-Fi or mobile data. The parts library, catalogs and motorcycle specs still work offline.':
      {
        'fil':
            'Galing sa internet ang mga shop, stock at presyo. Kumonekta '
            'sa Wi-Fi o mobile data. Gumagana pa rin offline ang listahan ng '
            'piyesa, catalog at specs ng motor.',
        'ceb':
            'Gikan sa internet ang mga shop, stock ug presyo. Konektar sa '
            'Wi-Fi o mobile data. Mogana gihapon offline ang listahan sa '
            'piyesa, catalog ug specs sa motor.',
      },
  'Messages need internet': {
    'fil': 'Kailangan ng internet ang mga mensahe',
    'ceb': 'Kinahanglan og internet ang mga mensahe',
  },
  'Your conversations with shops load from the internet. Connect to Wi-Fi or mobile data to read and send messages.':
      {
        'fil':
            'Galing sa internet ang usapan ninyo ng mga shop. Kumonekta sa '
            'Wi-Fi o mobile data para magbasa at magpadala ng mensahe.',
        'ceb':
            'Gikan sa internet ang inyong panag-istorya sa mga shop. '
            'Konektar sa Wi-Fi o mobile data aron makabasa ug makapadala og '
            'mensahe.',
      },
  'Your shop needs internet': {
    'fil': 'Kailangan ng internet ang shop mo',
    'ceb': 'Kinahanglan og internet ang imong shop',
  },
  'Managing your shop, items and stock needs an internet connection. Connect to Wi-Fi or mobile data and try again.':
      {
        'fil':
            'Kailangan ng internet para pamahalaan ang shop, items at '
            'stock mo. Kumonekta sa Wi-Fi o mobile data at subukan ulit.',
        'ceb':
            'Kinahanglan og internet aron madumala ang imong shop, items '
            'ug stock. Konektar sa Wi-Fi o mobile data ug sulayi pag-usab.',
      },
  'Checking…': {'fil': 'Sinusuri…', 'ceb': 'Gisusi…'},
  "AI scanning needs internet. You're offline, but you can still search parts by name.":
      {
        'fil':
            'Kailangan ng internet ang AI scan. Offline ka, pero puwede ka '
            'pa ring maghanap ng piyesa ayon sa pangalan.',
        'ceb':
            'Kinahanglan og internet ang AI scan. Offline ka, pero '
            'makapangita ka gihapon og piyesa pinaagi sa ngalan.',
      },

  // ---- Saved shop (offline) ----
  'SAVED FOR OFFLINE': {
    'fil': 'NAKA-SAVE PARA SA OFFLINE',
    'ceb': 'NA-SAVE PARA SA OFFLINE',
  },
  '{count} items · saved {time}': {
    'fil': '{count} items · na-save {time}',
    'ceb': '{count} ka items · na-save {time}',
  },
  'Saved {time}. Prices and stock may have changed; ask the shop to confirm.': {
    'fil':
        'Na-save {time}. Maaaring nagbago na ang presyo at stock; '
        'itanong sa shop para makasiguro.',
    'ceb':
        'Na-save {time}. Basin nausab na ang presyo ug stock; pangutan-a '
        'ang shop aron makasiguro.',
  },
  'This shop had no items when it was saved.': {
    'fil': 'Walang items ang shop na ito noong na-save.',
    'ceb': 'Walay items kini nga shop sa dihang na-save.',
  },
  'In stock: {count}': {
    'fil': 'May stock: {count}',
    'ceb': 'Naay stock: {count}',
  },
  'Out of stock': {'fil': 'Ubos na', 'ceb': 'Wala nay stock'},
  'In stock: {count} (when saved)': {
    'fil': 'May stock: {count} (noong na-save)',
    'ceb': 'Naay stock: {count} (sa dihang na-save)',
  },
  'Out of stock (when saved)': {
    'fil': 'Ubos na (noong na-save)',
    'ceb': 'Wala nay stock (sa dihang na-save)',
  },
  'Fits all motorcycles': {
    'fil': 'Kasya sa lahat ng motor',
    'ceb': 'Mohaum sa tanang motor',
  },

  // ---- Shop tab ----
  'SHOP': {'fil': 'SHOP', 'ceb': 'SHOP'},
  'Visit a shop': {'fil': 'Bisitahin ang shop', 'ceb': 'Bisitaha ang shop'},
  'See all shops': {'fil': 'Lahat ng shop', 'ceb': 'Tanang shop'},
  'View shop': {'fil': 'Tingnan ang shop', 'ceb': 'Tan-awa ang shop'},
  'View all in Shop': {
    'fil': 'Tingnan lahat sa Shop',
    'ceb': 'Tan-awa tanan sa Shop',
  },
  'Message shop': {'fil': 'I-message ang shop', 'ceb': 'I-message ang shop'},
  'Message seller': {
    'fil': 'I-message ang seller',
    'ceb': 'I-message ang seller',
  },
  'Message on Facebook': {
    'fil': 'Mag-message sa Facebook',
    'ceb': 'Mag-message sa Facebook',
  },
  'View Facebook page': {
    'fil': 'Tingnan ang Facebook page',
    'ceb': 'Tan-awa ang Facebook page',
  },
  'Start chat': {'fil': 'Magsimula ng chat', 'ceb': 'Sugdi ang chat'},
  'Asking about this item': {
    'fil': 'Nagtatanong tungkol sa item na ito',
    'ceb': 'Nangutana bahin niini nga item',
  },
  "Can't load messages": {
    'fil': 'Hindi ma-load ang mga mensahe',
    'ceb': 'Dili ma-load ang mga mensahe',
  },
  'Could not open the chat. Try again.': {
    'fil': 'Hindi mabuksan ang chat. Subukan ulit.',
    'ceb': 'Dili maablihan ang chat. Sulayi pag-usab.',
  },
  'Could not open the seller contact.': {
    'fil': 'Hindi mabuksan ang contact ng seller.',
    'ceb': 'Dili maablihan ang contact sa seller.',
  },
  'Could not open the store.': {
    'fil': 'Hindi mabuksan ang tindahan.',
    'ceb': 'Dili maablihan ang tindahan.',
  },
  'Visit store': {
    'fil': 'Bisitahin ang tindahan',
    'ceb': 'Bisitaha ang tindahan',
  },
  'No products listed yet.': {
    'fil': 'Wala pang nakalistang produkto.',
    'ceb': 'Wala pay nalistang produkto.',
  },
  'This item is no longer listed.': {
    'fil': 'Hindi na nakalista ang item na ito.',
    'ceb': 'Dili na nakalista kini nga item.',
  },
  'No local shop has this item in stock.': {
    'fil': 'Walang lokal na shop na may stock nito.',
    'ceb': 'Walay lokal nga shop nga naay stock niini.',
  },
  'Available at these local shops:': {
    'fil': 'Mabibili sa mga lokal na shop na ito:',
    'ceb': 'Mapalit niini nga mga lokal nga shop:',
  },
  'Prices may have changed. You pay on the marketplace.': {
    'fil': 'Maaaring nagbago ang presyo. Sa marketplace ka magbabayad.',
    'ceb': 'Basin nausab ang presyo. Sa marketplace ka mobayad.',
  },
  'Which motorcycle do you ride?': {
    'fil': 'Anong motor ang gamit mo?',
    'ceb': 'Unsang motor ang imong gamit?',
  },
  'Clear my motorcycle': {
    'fil': 'Alisin ang motor ko',
    'ceb': 'Kuhaa ang akong motor',
  },
  'Could not load the motorcycle list.': {
    'fil': 'Hindi ma-load ang listahan ng motor.',
    'ceb': 'Dili ma-load ang listahan sa motor.',
  },
  'Find in shop': {'fil': 'Hanapin sa shop', 'ceb': 'Pangitaa sa shop'},

  // ---- Reviews ----
  'Reviews': {'fil': 'Mga review', 'ceb': 'Mga review'},
  'No reviews yet': {'fil': 'Wala pang review', 'ceb': 'Wala pay review'},
  'No reviews yet. Buyers who message this shop can rate it.': {
    'fil':
        'Wala pang review. Puwedeng mag-rate ang mga buyer na nag-message '
        'sa shop na ito.',
    'ceb':
        'Wala pay review. Makahatag og rating ang mga buyer nga '
        'nag-message niini nga shop.',
  },
  'Message this shop first, then you can rate it.': {
    'fil': 'I-message muna ang shop, saka ka puwedeng mag-rate.',
    'ceb': 'I-message una ang shop, unya makahatag ka og rating.',
  },
  'Rate this shop': {'fil': 'I-rate ang shop', 'ceb': 'I-rate ang shop'},
  'Edit your review': {
    'fil': 'I-edit ang review mo',
    'ceb': 'I-edit ang imong review',
  },
  'Rate {shop}': {'fil': 'I-rate ang {shop}', 'ceb': 'I-rate ang {shop}'},
  'Your name': {'fil': 'Pangalan mo', 'ceb': 'Imong ngalan'},
  'Your review (optional)': {
    'fil': 'Review mo (opsyonal)',
    'ceb': 'Imong review (opsyonal)',
  },
  'How was the service, price and parts?': {
    'fil': 'Kumusta ang serbisyo, presyo at piyesa?',
    'ceb': 'Kumusta ang serbisyo, presyo ug piyesa?',
  },
  'Post review': {'fil': 'I-post ang review', 'ceb': 'I-post ang review'},
  'Saving…': {'fil': 'Sine-save…', 'ceb': 'Gi-save…'},
  'Tap the stars to choose a rating.': {
    'fil': 'I-tap ang mga bituin para pumili ng rating.',
    'ceb': 'I-tap ang mga bituon aron mopili og rating.',
  },
  '(you)': {'fil': '(ikaw)', 'ceb': '(ikaw)'},
  '{count} review': {'fil': '{count} review', 'ceb': '{count} ka review'},
  '{count} reviews': {'fil': '{count} na review', 'ceb': '{count} ka review'},

  // ---- Search ----
  'No part matches your search.': {
    'fil': 'Walang piyesang tugma sa hinanap mo.',
    'ceb': 'Walay piyesa nga mohaum sa imong gipangita.',
  },
  'MATCHES YOUR SEARCH': {
    'fil': 'TUGMA SA HINANAP MO',
    'ceb': 'MOHAUM SA GIPANGITA',
  },
  'Clear search': {'fil': 'Burahin ang hinanap', 'ceb': 'Papasa ang gipangita'},
  'Find videos & details on Google': {
    'fil': 'Maghanap ng video at detalye sa Google',
    'ceb': 'Pangitag video ug detalye sa Google',
  },
  'Could not open the Google search link.': {
    'fil': 'Hindi mabuksan ang Google search link.',
    'ceb': 'Dili maablihan ang Google search link.',
  },

  // ---- Scan ----
  'Identify a part': {'fil': 'Kilalanin ang piyesa', 'ceb': 'Ilha ang piyesa'},
  'Start with a clear photo': {
    'fil': 'Magsimula sa malinaw na litrato',
    'ceb': 'Sugdi sa klaro nga litrato',
  },
  'Take a photo': {'fil': 'Kumuha ng litrato', 'ceb': 'Pagkuha og litrato'},
  'Choose from gallery': {
    'fil': 'Pumili sa gallery',
    'ceb': 'Pagpili sa gallery',
  },
  'Better input, better match': {
    'fil': 'Mas maayos na litrato, mas tamang resulta',
    'ceb': 'Mas maayo nga litrato, mas sakto nga resulta',
  },
  'Place the part on a plain surface. Avoid glare and keep its full shape in frame.':
      {
        'fil':
            'Ilagay ang piyesa sa plain na lugar. Iwasan ang silaw at '
            'ipakita ang buong hugis nito.',
        'ceb':
            'Ibutang ang piyesa sa plain nga lugar. Likayi ang silaw ug '
            'ipakita ang tibuok porma niini.',
      },
  'Photograph labels, bolt holes, connectors, and the full silhouette when possible.':
      {
        'fil':
            'Kunan ang label, butas ng bolt, connector at buong hugis '
            'kung kaya.',
        'ceb':
            'Kuhai ang label, lungag sa bolt, connector ug tibuok porma '
            'kung mahimo.',
      },
  'Camera or gallery · JPG, PNG, WEBP · 10 MB max': {
    'fil': 'Camera o gallery · JPG, PNG, WEBP · hanggang 10 MB',
    'ceb': 'Camera o gallery · JPG, PNG, WEBP · hangtod 10 MB',
  },
  'Identifying the part…': {
    'fil': 'Kinikilala ang piyesa…',
    'ceb': 'Giila ang piyesa…',
  },
  'AI match': {'fil': 'Tugma ayon sa AI', 'ceb': 'Mohaum sumala sa AI'},
  'Not sure? Retake the photo closer, or search the library.': {
    'fil':
        'Hindi sigurado? Kunan ulit nang mas malapit, o hanapin sa listahan.',
    'ceb':
        'Dili sigurado? Kuhai pag-usab nga mas duol, o pangitaa sa listahan.',
  },
  "This doesn't look like a motorcycle part. Try another photo with the part filling most of the frame.":
      {
        'fil':
            'Mukhang hindi ito piyesa ng motor. Subukan ang ibang litrato '
            'na halos buong frame ang piyesa.',
        'ceb':
            'Morag dili kini piyesa sa motor. Sulayi ang laing litrato '
            'nga hapit tibuok frame ang piyesa.',
      },
  'Starting camera…': {
    'fil': 'Binubuksan ang camera…',
    'ceb': 'Giablihan ang camera…',
  },
  'Camera unavailable': {'fil': 'Walang camera', 'ceb': 'Walay camera'},
  'Fit the part inside the frame': {
    'fil': 'Ipasok ang piyesa sa loob ng frame',
    'ceb': 'Isulod ang piyesa sulod sa frame',
  },
  'Open camera app instead': {
    'fil': 'Buksan na lang ang camera app',
    'ceb': 'Ablihi na lang ang camera app',
  },
  'Upload photos instead': {
    'fil': 'Mag-upload na lang ng litrato',
    'ceb': 'Mag-upload na lang og litrato',
  },
  'You can also close the camera and upload a photo from the Scan tab.': {
    'fil':
        'Puwede mo ring isara ang camera at mag-upload ng litrato sa Scan '
        'tab.',
    'ceb':
        'Mahimo usab nimo sirad-an ang camera ug mag-upload og litrato '
        'sa Scan tab.',
  },
  'Pinch or double-tap to zoom': {
    'fil': 'I-pinch o i-double-tap para mag-zoom',
    'ceb': 'I-pinch o i-double-tap aron mo-zoom',
  },
  'Photo unavailable': {'fil': 'Walang litrato', 'ceb': 'Walay litrato'},

  // ---- Catalogs and motorcycles ----
  'Parts by motorcycle': {
    'fil': 'Piyesa ayon sa motor',
    'ceb': 'Piyesa sumala sa motor',
  },
  'BRAND': {'fil': 'BRAND', 'ceb': 'BRAND'},
  'Available variants': {'fil': 'Mga variant', 'ceb': 'Mga variant'},
  'Motorcycle gallery': {'fil': 'Gallery ng motor', 'ceb': 'Gallery sa motor'},
  'No vehicle image available': {
    'fil': 'Walang litrato ng sasakyan',
    'ceb': 'Walay litrato sa sakyanan',
  },
  'Browse the supplied parts list by category.': {
    'fil': 'Tingnan ang listahan ng piyesa ayon sa kategorya.',
    'ceb': 'Tan-awa ang listahan sa piyesa sumala sa kategorya.',
  },
  'AVAILABLE CHOICES': {'fil': 'MGA PAGPIPILIAN', 'ceb': 'MGA KAPILIAN'},
  'No catalog entries in this group yet': {
    'fil': 'Wala pang laman ang grupong ito',
    'ceb': 'Wala pay sulod kini nga grupo',
  },
  'Catalog entries are starter records. Check product specifications and availability with the seller.':
      {
        'fil':
            'Panimula lang ang mga nakalista. Alamin sa seller ang specs '
            'at kung may stock.',
        'ceb':
            'Sinugdanan lang ang mga nalista. Pangutan-a ang seller bahin '
            'sa specs ug kung naay stock.',
      },
  'Tap a size to see a photo.': {
    'fil': 'I-tap ang sukat para makita ang litrato.',
    'ceb': 'I-tap ang sukod aron makita ang litrato.',
  },
  "Not listed for this motorcycle yet. Check the owner's manual or ask a shop.":
      {
        'fil':
            "Hindi pa nakalista para sa motor na ito. Tingnan ang owner's "
            'manual o magtanong sa shop.',
        'ceb':
            "Wala pa nakalista para niini nga motor. Tan-awa ang owner's "
            'manual o pangutana sa shop.',
      },
  'Not listed. Ask the seller.': {
    'fil': 'Hindi nakalista. Itanong sa seller.',
    'ceb': 'Wala nakalista. Pangutan-a ang seller.',
  },
  'Suggested Retail Price (SRP)': {
    'fil': 'Suggested Retail Price (SRP)',
    'ceb': 'Suggested Retail Price (SRP)',
  },

  // ---- Shop owner ----
  'Shop owner access': {
    'fil': 'Para sa may-ari ng shop',
    'ceb': 'Para sa tag-iya sa shop',
  },
  'Manage your shop': {
    'fil': 'Pamahalaan ang shop mo',
    'ceb': 'Dumalaha ang imong shop',
  },
  'Forgot password?': {
    'fil': 'Nakalimutan ang password?',
    'ceb': 'Nakalimtan ang password?',
  },
  'Reset password': {
    'fil': 'I-reset ang password',
    'ceb': 'I-reset ang password',
  },
  'Send reset email': {
    'fil': 'Ipadala ang reset email',
    'ceb': 'Ipadala ang reset email',
  },
  'Password reset email sent. Check your inbox.': {
    'fil': 'Naipadala na ang reset email. Tingnan ang inbox mo.',
    'ceb': 'Napadala na ang reset email. Tan-awa ang imong inbox.',
  },
  'Account created. Check your inbox to verify your email.': {
    'fil':
        'Nagawa na ang account. Tingnan ang inbox mo para i-verify ang '
        'email.',
    'ceb':
        'Nahimo na ang account. Tan-awa ang imong inbox aron i-verify '
        'ang email.',
  },
  'Verify your email': {
    'fil': 'I-verify ang email mo',
    'ceb': 'I-verify ang imong email',
  },
  'I have verified': {'fil': 'Na-verify ko na', 'ceb': 'Na-verify na nako'},
  'Resend email': {
    'fil': 'Ipadala ulit ang email',
    'ceb': 'Ipadala pag-usab ang email',
  },
  'Sign out': {'fil': 'Mag-sign out', 'ceb': 'Mag-sign out'},
  'Sign out?': {'fil': 'Mag-sign out?', 'ceb': 'Mag-sign out?'},
  'You will need to sign in again to manage your shop.': {
    'fil': 'Kailangan mong mag-sign in ulit para pamahalaan ang shop mo.',
    'ceb':
        'Kinahanglan nimo mag-sign in pag-usab aron madumala ang imong '
        'shop.',
  },
  'Shop profile': {'fil': 'Profile ng shop', 'ceb': 'Profile sa shop'},
  'Shop picture': {'fil': 'Litrato ng shop', 'ceb': 'Litrato sa shop'},
  'Shown on the shop list and at the top of your shop page.': {
    'fil': 'Makikita sa listahan ng shop at sa itaas ng page ng shop mo.',
    'ceb': 'Makita sa listahan sa shop ug sa ibabaw sa page sa imong shop.',
  },
  'Save your shop details first, then add a picture.': {
    'fil': 'I-save muna ang detalye ng shop, saka magdagdag ng litrato.',
    'ceb': 'I-save una ang detalye sa shop, unya idugang ang litrato.',
  },
  'The new photo uploads when you save.': {
    'fil': 'Mag-a-upload ang bagong litrato pag nag-save ka.',
    'ceb': 'Ma-upload ang bag-ong litrato inig save nimo.',
  },
  'Picture uploads need the online shop.': {
    'fil': 'Kailangan ng online shop para mag-upload ng litrato.',
    'ceb': 'Kinahanglan og online shop aron maka-upload og litrato.',
  },
  'Customer messages': {
    'fil': 'Mensahe ng customer',
    'ceb': 'Mensahe sa customer',
  },
  'Add your shop name, location, and details. Products you list will appear in the Shop tab.':
      {
        'fil':
            'Ilagay ang pangalan, lokasyon at detalye ng shop mo. Lalabas '
            'sa Shop tab ang mga produktong ilista mo.',
        'ceb':
            'Ibutang ang ngalan, lokasyon ug detalye sa imong shop. '
            'Mogawas sa Shop tab ang mga produkto nga imong ilista.',
      },
  'Create your shop listing before adding products.': {
    'fil': 'Gumawa muna ng shop bago magdagdag ng produkto.',
    'ceb': 'Paghimo una og shop sa dili pa magdugang og produkto.',
  },
  'Save and view shop': {
    'fil': 'I-save at tingnan ang shop',
    'ceb': 'I-save ug tan-awa ang shop',
  },
  'Save shop changes?': {
    'fil': 'I-save ang mga pagbabago?',
    'ceb': 'I-save ang mga kausaban?',
  },
  'Save your shop details and return to the shop, or go back to keep editing.':
      {
        'fil':
            'I-save ang detalye ng shop at bumalik, o bumalik para '
            'ituloy ang pag-edit.',
        'ceb':
            'I-save ang detalye sa shop ug mobalik, o mobalik aron '
            'ipadayon ang pag-edit.',
      },
  'Back to editing': {'fil': 'Bumalik sa pag-edit', 'ceb': 'Balik sa pag-edit'},
  'Keep editing': {
    'fil': 'Ituloy ang pag-edit',
    'ceb': 'Padayona ang pag-edit',
  },
  'Discard': {'fil': 'Itapon', 'ceb': 'Ilabay'},
  'Discard changes?': {
    'fil': 'Itapon ang mga pagbabago?',
    'ceb': 'Ilabay ang mga kausaban?',
  },
  'Your shop details have unsaved changes. Leave without saving?': {
    'fil':
        'May hindi pa naka-save sa detalye ng shop mo. Aalis nang hindi '
        'nagse-save?',
    'ceb':
        'Naay wala pa ma-save sa detalye sa imong shop. Mobiya nga dili '
        'mo-save?',
  },
  'Delete shop': {'fil': 'Burahin ang shop', 'ceb': 'Papasa ang shop'},
  'Delete shop?': {'fil': 'Burahin ang shop?', 'ceb': 'Papasa ang shop?'},
  'Delete your shop profile and all of its products? This cannot be undone.': {
    'fil':
        'Burahin ang shop at lahat ng produkto nito? Hindi na ito '
        'maibabalik.',
    'ceb':
        'Papason ang shop ug tanang produkto niini? Dili na kini '
        'mabalik.',
  },
  'Delete product': {
    'fil': 'Burahin ang produkto',
    'ceb': 'Papasa ang produkto',
  },
  'Delete product?': {
    'fil': 'Burahin ang produkto?',
    'ceb': 'Papasa ang produkto?',
  },
  'Edit product': {'fil': 'I-edit ang produkto', 'ceb': 'I-edit ang produkto'},
  'Save product details': {
    'fil': 'I-save ang detalye ng produkto',
    'ceb': 'I-save ang detalye sa produkto',
  },
  'View my items': {
    'fil': 'Tingnan ang mga item ko',
    'ceb': 'Tan-awa ang akong mga item',
  },
  'Add Item': {'fil': 'Magdagdag ng Item', 'ceb': 'Pagdugang og Item'},
  'Add another item': {
    'fil': 'Magdagdag ng isa pa',
    'ceb': 'Pagdugang og usa pa',
  },
  'Post Item': {'fil': 'I-post ang Item', 'ceb': 'I-post ang Item'},
  'Item posted!': {
    'fil': 'Na-post na ang item!',
    'ceb': 'Na-post na ang item!',
  },
  'Proceed to Adding': {
    'fil': 'Ituloy ang pagdagdag',
    'ceb': 'Padayon sa pagdugang',
  },
  'Add image': {'fil': 'Magdagdag ng litrato', 'ceb': 'Pagdugang og litrato'},
  'Add photos': {
    'fil': 'Magdagdag ng mga litrato',
    'ceb': 'Pagdugang og mga litrato',
  },
  'Cover': {'fil': 'Cover', 'ceb': 'Cover'},
  'Photo uploads are not set up yet. Paste a photo link below instead.': {
    'fil':
        'Hindi pa naka-set up ang pag-upload. Mag-paste na lang ng link '
        'ng litrato sa ibaba.',
    'ceb':
        'Wala pa ma-set up ang pag-upload. Pag-paste na lang og link sa '
        'litrato sa ubos.',
  },
  'Which motorcycles does this fit?': {
    'fil': 'Saang mga motor ito kasya?',
    'ceb': 'Asang mga motor kini mohaum?',
  },
  'Universal / Fits all motorcycles': {
    'fil': 'Universal / Kasya sa lahat ng motor',
    'ceb': 'Universal / Mohaum sa tanang motor',
  },
  'All motorcycles (universal)': {
    'fil': 'Lahat ng motor (universal)',
    'ceb': 'Tanang motor (universal)',
  },
  'Please check at least 1 motorcycle, or choose Universal.': {
    'fil': 'Pumili ng kahit 1 motor, o piliin ang Universal.',
    'ceb': 'Pagpili og bisan 1 ka motor, o pilia ang Universal.',
  },
  "Can't find your part? Type it here": {
    'fil': 'Hindi makita ang piyesa mo? I-type dito',
    'ceb': 'Dili makita ang imong piyesa? I-type diri',
  },
  'Yes, use it': {'fil': 'Oo, gamitin', 'ceb': 'Oo, gamiton'},
  'No, keep mine': {
    'fil': 'Hindi, sa akin na lang',
    'ceb': 'Dili, akoa na lang',
  },

  // ---- More screens ----
  'All other parts & items': {
    'fil': 'Iba pang piyesa at item',
    'ceb': 'Uban pang piyesa ug item',
  },
  'Back': {'fil': 'Bumalik', 'ceb': 'Balik'},
  'Back to home': {'fil': 'Bumalik sa Home', 'ceb': 'Balik sa Home'},
  'Back to owner sign in': {
    'fil': 'Bumalik sa sign in ng may-ari',
    'ceb': 'Balik sa sign in sa tag-iya',
  },
  'Back to part groups': {
    'fil': 'Bumalik sa mga grupo ng piyesa',
    'ceb': 'Balik sa mga grupo sa piyesa',
  },
  'Brand': {'fil': 'Brand', 'ceb': 'Brand'},
  'Camera preview': {'fil': 'Preview ng camera', 'ceb': 'Preview sa camera'},
  'Can\'t load shops': {
    'fil': 'Hindi ma-load ang mga shop',
    'ceb': 'Dili ma-load ang mga shop',
  },
  'Capture photo': {'fil': 'Kumuha ng litrato', 'ceb': 'Pagkuha og litrato'},
  'Category': {'fil': 'Kategorya', 'ceb': 'Kategorya'},
  'City, province': {'fil': 'Lungsod, probinsya', 'ceb': 'Siyudad, probinsya'},
  'Clear shop search': {
    'fil': 'Burahin ang hinanap sa shop',
    'ceb': 'Papasa ang gipangita sa shop',
  },
  'Close zoomed image': {
    'fil': 'Isara ang naka-zoom na litrato',
    'ceb': 'Sirad-i ang na-zoom nga litrato',
  },
  'Confirm password': {
    'fil': 'Kumpirmahin ang password',
    'ceb': 'Kumpirmaha ang password',
  },
  'Could not load shops': {
    'fil': 'Hindi ma-load ang mga shop',
    'ceb': 'Dili ma-load ang mga shop',
  },
  'Cover photo URL': {
    'fil': 'URL ng cover na litrato',
    'ceb': 'URL sa cover nga litrato',
  },
  'Description or information': {
    'fil': 'Paglalarawan o impormasyon',
    'ceb': 'Deskripsyon o impormasyon',
  },
  'Dismiss': {'fil': 'Isara', 'ceb': 'Sirad-i'},
  'Email address': {'fil': 'Email address', 'ceb': 'Email address'},
  'Find "{part}" in shops': {
    'fil': 'Hanapin ang "{part}" sa mga shop',
    'ceb': 'Pangitaa ang "{part}" sa mga shop',
  },
  'Fits: {motorcycles}': {
    'fil': 'Kasya sa: {motorcycles}',
    'ceb': 'Mohaum sa: {motorcycles}',
  },
  'Full name': {'fil': 'Buong pangalan', 'ceb': 'Tibuok ngalan'},
  'Image URL': {'fil': 'URL ng litrato', 'ceb': 'URL sa litrato'},
  'Information': {'fil': 'Impormasyon', 'ceb': 'Impormasyon'},
  'Location': {'fil': 'Lokasyon', 'ceb': 'Lokasyon'},
  'MODEL': {'fil': 'MODELO', 'ceb': 'MODELO'},
  'More parts & accessories': {
    'fil': 'Iba pang piyesa at accessory',
    'ceb': 'Uban pang piyesa ug accessory',
  },
  'My messages': {'fil': 'Mga mensahe ko', 'ceb': 'Akong mga mensahe'},
  'Next motorcycle variant': {
    'fil': 'Susunod na variant',
    'ceb': 'Sunod nga variant',
  },
  'No items found in shops for "{query}". Matching parts are listed below.': {
    'fil': 'Walang nakitang item sa mga shop para sa "{query}". Nasa ibaba ang mga tugmang piyesa.',
    'ceb': 'Walay nakit-ang item sa mga shop para sa "{query}". Anaa sa ubos ang mga mohaum nga piyesa.',
  },
  'No matching records yet': {
    'fil': 'Wala pang tugma',
    'ceb': 'Wala pay mohaum',
  },
  'No messages yet.': {'fil': 'Wala pang mensahe.', 'ceb': 'Wala pay mensahe.'},
  'No messages yet. Buyers can message you from your items.': {
    'fil': 'Wala pang mensahe. Puwede kang i-message ng mga buyer mula sa mga item mo.',
    'ceb': 'Wala pay mensahe. Makapadala og mensahe ang mga buyer gikan sa imong mga item.',
  },
  'No messages yet. Tap "Message seller" on an item to ask a shop.': {
    'fil': 'Wala pang mensahe. I-tap ang "I-message ang seller" sa isang item para magtanong sa shop.',
    'ceb': 'Wala pay mensahe. I-tap ang "I-message ang seller" sa usa ka item aron mangutana sa shop.',
  },
  'No shops yet': {'fil': 'Wala pang shop', 'ceb': 'Wala pay shop'},
  'Not available, please type it in': {
    'fil': 'Wala sa listahan, i-type na lang',
    'ceb': 'Wala sa listahan, i-type na lang',
  },
  'Not near a shop? Search these marketplaces.': {
    'fil': 'Malayo sa shop? Maghanap sa mga marketplace na ito.',
    'ceb': 'Layo sa shop? Pangita niini nga mga marketplace.',
  },
  'Part name, part number or shop': {
    'fil': 'Pangalan o numero ng piyesa, o shop',
    'ceb': 'Ngalan o numero sa piyesa, o shop',
  },
  'Parts': {'fil': 'Mga piyesa', 'ceb': 'Mga piyesa'},
  'Parts library': {'fil': 'Listahan ng piyesa', 'ceb': 'Listahan sa piyesa'},
  'Password': {'fil': 'Password', 'ceb': 'Password'},
  'Previous motorcycle variant': {
    'fil': 'Naunang variant',
    'ceb': 'Miaging variant',
  },
  'Price (PHP)': {'fil': 'Presyo (PHP)', 'ceb': 'Presyo (PHP)'},
  'Product name': {'fil': 'Pangalan ng produkto', 'ceb': 'Ngalan sa produkto'},
  'Product options': {
    'fil': 'Mga opsyon ng produkto',
    'ceb': 'Mga opsyon sa produkto',
  },
  'Quantity': {'fil': 'Dami', 'ceb': 'Gidaghanon'},
  'Related to "{query}"': {
    'fil': 'Kaugnay ng "{query}"',
    'ceb': 'May kalabotan sa "{query}"',
  },
  'Remove item': {'fil': 'Alisin ang item', 'ceb': 'Kuhaa ang item'},
  'Remove photo': {'fil': 'Alisin ang litrato', 'ceb': 'Kuhaa ang litrato'},
  'Retake photo': {
    'fil': 'Kumuha ulit ng litrato',
    'ceb': 'Pagkuha pag-usab og litrato',
  },
  'Say hello to {shop}. Ask about price, stock or fit.': {
    'fil':
        'Batiin ang {shop}. Magtanong tungkol sa presyo, stock o kung kasya.',
    'ceb':
        'Kumustaha ang {shop}. Pangutana bahin sa presyo, stock o kung mohaum.',
  },
  'Search motorcycle…': {'fil': 'Maghanap ng motor…', 'ceb': 'Pangitag motor…'},
  'Search shops, parts, or locations': {
    'fil': 'Maghanap ng shop, piyesa o lugar',
    'ceb': 'Pangitag shop, piyesa o lugar',
  },
  'Search the parts library or live shop listings.': {
    'fil': 'Maghanap sa listahan ng piyesa o sa mga item ng shop.',
    'ceb': 'Pangita sa listahan sa piyesa o sa mga item sa shop.',
  },
  'Seller on MotoScan': {
    'fil': 'Seller sa MotoScan',
    'ceb': 'Seller sa MotoScan',
  },
  'Send': {'fil': 'Ipadala', 'ceb': 'Ipadala'},
  'Set as cover': {'fil': 'Gawing cover', 'ceb': 'Himoang cover'},
  'Shop Facebook page (optional)': {
    'fil': 'Facebook page ng shop (opsyonal)',
    'ceb': 'Facebook page sa shop (opsyonal)',
  },
  'Shop information': {
    'fil': 'Impormasyon ng shop',
    'ceb': 'Impormasyon sa shop',
  },
  'Shop listings': {'fil': 'Mga item sa shop', 'ceb': 'Mga item sa shop'},
  'Shop name': {'fil': 'Pangalan ng shop', 'ceb': 'Ngalan sa shop'},
  'Shop online': {'fil': 'Bumili online', 'ceb': 'Palit online'},
  'Shopee or Lazada store link (optional)': {
    'fil': 'Link ng Shopee o Lazada store (opsyonal)',
    'ceb': 'Link sa Shopee o Lazada store (opsyonal)',
  },
  'Shown to the seller': {
    'fil': 'Makikita ng seller',
    'ceb': 'Makita sa seller',
  },
  'Specifications': {'fil': 'Mga detalye', 'ceb': 'Mga detalye'},
  'Start typing to search': {
    'fil': 'Mag-type para maghanap',
    'ceb': 'Pag-type aron mangita',
  },
  'Switch camera': {'fil': 'Palitan ang camera', 'ceb': 'Ilisan ang camera'},
  'Try a broader part name, a shop name, or another category. Only in-stock shop items are listed.':
      {
        'fil': 'Subukan ang mas pangkalahatang pangalan ng piyesa, pangalan ng shop, o ibang kategorya. Mga item na may stock lang ang nakalista.',
        'ceb': 'Sulayi ang mas kinatibuk-ang ngalan sa piyesa, ngalan sa shop, o laing kategorya. Mga item nga naay stock lang ang nalista.',
      },
  'VARIANT': {'fil': 'VARIANT', 'ceb': 'VARIANT'},
  'Visit shop': {'fil': 'Bisitahin ang shop', 'ceb': 'Bisitaha ang shop'},
  'Write a message…': {
    'fil': 'Sumulat ng mensahe…',
    'ceb': 'Pagsulat og mensahe…',
  },
  '{category} · {confidence} confidence': {
    'fil': '{category} · {confidence} na kumpiyansa',
    'ceb': '{category} · {confidence} nga kasiguroan',
  },
  '{count} in stock': {
    'fil': '{count} ang may stock',
    'ceb': '{count} ang naay stock',
  },
  'high': {'fil': 'mataas', 'ceb': 'taas'},
  'medium': {'fil': 'katamtaman', 'ceb': 'tunga-tunga'},
  'low': {'fil': 'mababa', 'ceb': 'ubos'},
  '✅ Fits these motorcycles:': {
    'fil': '✅ Kasya sa mga motor na ito:',
    'ceb': '✅ Mohaum niini nga mga motor:',
  },
  'Power & performance': {
    'fil': 'Lakas at performance',
    'ceb': 'Kusog ug performance',
  },
  'Wiring & charge': {'fil': 'Wiring at charging', 'ceb': 'Wiring ug charging'},
  'Smooth the ride': {
    'fil': 'Para sa maayos na takbo',
    'ceb': 'Para hapsay ang dagan',
  },
  'Wheels & tires': {'fil': 'Gulong at goma', 'ceb': 'Ligid ug goma'},
  'Grip & roll': {'fil': 'Kapit at takbo', 'ceb': 'Kapot ug dagan'},
  'Body parts': {'fil': 'Piyesa ng body', 'ceb': 'Piyesa sa body'},
  'Panels & protection': {
    'fil': 'Panel at proteksyon',
    'ceb': 'Panel ug proteksyon',
  },
  'Upgrade your ride': {
    'fil': 'I-upgrade ang motor mo',
    'ceb': 'I-upgrade ang imong motor',
  },
  'Keep it road-ready': {
    'fil': 'Laging handa sa biyahe',
    'ceb': 'Kanunay andam sa biyahe',
  },
  'Tires, battery & oil': {
    'fil': 'Goma, baterya at langis',
    'ceb': 'Goma, baterya ug lana',
  },
  'Your motorcycle': {'fil': 'Motor mo', 'ceb': 'Imong motor'},
  'DESCRIPTION': {'fil': 'PAGLALARAWAN', 'ceb': 'DESKRIPSYON'},
  'Condition': {'fil': 'Kondisyon', 'ceb': 'Kondisyon'},
  'Choose a brand': {'fil': 'Pumili ng brand', 'ceb': 'Pagpili og brand'},
  'Key Specifications & Features': {
    'fil': 'Mahahalagang detalye at feature',
    'ceb': 'Importanteng detalye ug feature',
  },
  'Pricing (Philippines)': {
    'fil': 'Presyo (Pilipinas)',
    'ceb': 'Presyo (Pilipinas)',
  },
  'Ratings & reviews': {
    'fil': 'Mga rating at review',
    'ceb': 'Mga rating ug review',
  },
  'Reviews of {shop}': {
    'fil': 'Mga review ng {shop}',
    'ceb': 'Mga review sa {shop}',
  },
  'See all {count} reviews': {
    'fil': 'Tingnan lahat ng {count} review',
    'ceb': 'Tan-awa ang tanang {count} ka review',
  },
  'See reviews': {
    'fil': 'Tingnan ang mga review',
    'ceb': 'Tan-awa ang mga review',
  },
  'Just now': {'fil': 'Ngayon lang', 'ceb': 'Karon lang'},
  '{count} min ago': {
    'fil': '{count} min ang nakalipas',
    'ceb': '{count} min na ang milabay',
  },
  '{count} h ago': {
    'fil': '{count} oras ang nakalipas',
    'ceb': '{count} ka oras na ang milabay',
  },
  '{count} day ago': {
    'fil': '{count} araw ang nakalipas',
    'ceb': '{count} ka adlaw na ang milabay',
  },
  '{count} days ago': {
    'fil': '{count} araw ang nakalipas',
    'ceb': '{count} ka adlaw na ang milabay',
  },
  'Show password': {
    'fil': 'Ipakita ang password',
    'ceb': 'Ipakita ang password',
  },
  'Hide password': {'fil': 'Itago ang password', 'ceb': 'Tagoa ang password'},
  'YOUR SHOP': {'fil': 'SHOP MO', 'ceb': 'IMONG SHOP'},
  'Only you can see your shop for now. Buyers will see it once you add at least one item.':
      {
        'fil': 'Ikaw lang muna ang nakakakita ng shop mo. Makikita ito ng mga buyer kapag nagdagdag ka ng kahit isang item.',
        'ceb': 'Ikaw lang sa pagkakaron ang makakita sa imong shop. Makita kini sa mga buyer kung makadugang ka og bisan usa ka item.',
      },
  'Why this rating? (required)': {
    'fil': 'Bakit ganitong rating? (kailangan)',
    'ceb': 'Nganong kini nga rating? (kinahanglan)',
  },
  'Tell others why you gave this rating (at least 5 characters).': {
    'fil': 'Sabihin kung bakit ito ang rating mo (kahit 5 letra).',
    'ceb': 'Isulti kung nganong kini ang imong rating (bisan 5 ka letra).',
  },
  'Shop location': {'fil': 'Lokasyon ng shop', 'ceb': 'Lokasyon sa shop'},
  'View full map': {
    'fil': 'Tingnan ang buong mapa',
    'ceb': 'Tan-awa ang tibuok mapa',
  },
  'View map': {'fil': 'Tingnan sa mapa', 'ceb': 'Tan-awa sa mapa'},
  'Copy': {'fil': 'Kopyahin', 'ceb': 'Kopyaha'},
  'Address copied': {
    'fil': 'Nakopya ang address',
    'ceb': 'Nakopya ang address',
  },
  'Back to the shop': {'fil': 'Bumalik sa shop', 'ceb': 'Balik sa shop'},
  'Set shop location': {
    'fil': 'Itakda ang lokasyon ng shop',
    'ceb': 'Ibutang ang lokasyon sa shop',
  },
  'Change location': {
    'fil': 'Palitan ang lokasyon',
    'ceb': 'Ilisan ang lokasyon',
  },
  'Use my current location': {
    'fil': 'Gamitin ang kasalukuyan kong lokasyon',
    'ceb': 'Gamita ang akong lokasyon karon',
  },
  'Save this location': {
    'fil': 'I-save ang lokasyong ito',
    'ceb': 'I-save kini nga lokasyon',
  },
  'Shop location saved.': {
    'fil': 'Na-save ang lokasyon ng shop.',
    'ceb': 'Na-save ang lokasyon sa shop.',
  },
  'Shop location removed.': {
    'fil': 'Inalis ang lokasyon ng shop.',
    'ceb': 'Gikuha ang lokasyon sa shop.',
  },
  'Could not save the shop location:': {
    'fil': 'Hindi ma-save ang lokasyon ng shop:',
    'ceb': 'Dili ma-save ang lokasyon sa shop:',
  },
  'Pin your shop on the map so buyers can see exactly where it is.': {
    'fil': 'I-pin ang shop mo sa mapa para makita ng mga buyer kung saan ito eksakto.',
    'ceb': 'I-pin ang imong shop sa mapa aron makita sa mga buyer kung asa gyud kini.',
  },
  'Save your shop details first, then set its location.': {
    'fil': 'I-save muna ang detalye ng shop, saka itakda ang lokasyon.',
    'ceb': 'I-save una ang detalye sa shop, unya ibutang ang lokasyon.',
  },
  'Move the map until the pin is on your shop, or tap "Use my current location" while you are inside the shop.':
      {
        'fil': 'Igalaw ang mapa hanggang nasa shop mo ang pin, o i-tap ang "Gamitin ang kasalukuyan kong lokasyon" habang nasa loob ka ng shop.',
        'ceb': 'Iirog ang mapa hangtod naa sa imong shop ang pin, o i-tap ang "Gamita ang akong lokasyon karon" samtang naa ka sulod sa shop.',
      },
  'Turn on Location on your phone, then try again.': {
    'fil': 'I-on ang Location sa phone mo, saka subukan ulit.',
    'ceb': 'I-on ang Location sa imong phone, unya sulayi pag-usab.',
  },
  'Location permission was not allowed. Move the map to your shop instead.': {
    'fil': 'Hindi pinayagan ang location. Igalaw na lang ang mapa papunta sa shop mo.',
    'ceb': 'Wala gitugotan ang location. Iirog na lang ang mapa ngadto sa imong shop.',
  },
  'Could not find your location. Move the map to your shop instead.': {
    'fil': 'Hindi makita ang lokasyon mo. Igalaw na lang ang mapa papunta sa shop mo.',
    'ceb': 'Dili makita ang imong lokasyon. Iirog na lang ang mapa ngadto sa imong shop.',
  },
  'Finding your location…': {
    'fil': 'Hinahanap ang lokasyon mo…',
    'ceb': 'Gipangita ang imong lokasyon…',
  },
  'Stay inside your shop for the best pin.': {
    'fil': 'Manatili sa loob ng shop para tama ang pin.',
    'ceb': 'Pabilin sulod sa shop aron sakto ang pin.',
  },
  'Turn on Location': {'fil': 'I-on ang Location', 'ceb': 'I-on ang Location'},
  'Open app settings': {
    'fil': 'Buksan ang settings ng app',
    'ceb': 'Ablihi ang settings sa app',
  },
  'Find my location again': {
    'fil': 'Hanapin ulit ang lokasyon ko',
    'ceb': 'Pangitaa pag-usab ang akong lokasyon',
  },
  'The pin is where your phone is now. If it is a bit off, move the map until the pin is on your shop.':
      {
        'fil': 'Nasa kinaroroonan ng phone mo ang pin. Kung medyo mali, igalaw ang mapa hanggang nasa shop mo ang pin.',
        'ceb': 'Ang pin naa kung asa ang imong phone karon. Kung medyo sayop, iirog ang mapa hangtod naa sa imong shop ang pin.',
      },
  'Location is off. Turn it on so the app can pin your shop.': {
    'fil': 'Naka-off ang Location. I-on ito para ma-pin ng app ang shop mo.',
    'ceb':
        'Naka-off ang Location. I-on kini aron ma-pin sa app ang imong shop.',
  },
  'Location is blocked for MotoScan. Allow it in the app settings, or move the map to your shop.':
      {
        'fil': 'Naka-block ang Location para sa MotoScan. Payagan ito sa settings ng app, o igalaw ang mapa papunta sa shop mo.',
        'ceb': 'Naka-block ang Location para sa MotoScan. Tugoti kini sa settings sa app, o iirog ang mapa ngadto sa imong shop.',
      },
  'Satellite': {'fil': 'Satellite', 'ceb': 'Satellite'},
  'Map': {'fil': 'Mapa', 'ceb': 'Mapa'},
  'Back to the pin': {'fil': 'Bumalik sa pin', 'ceb': 'Balik sa pin'},
  'Tap the map where your shop is to place the pin.': {
    'fil': 'I-tap ang mapa kung nasaan ang shop mo para ilagay ang pin.',
    'ceb': 'I-tap ang mapa kung asa ang imong shop aron ibutang ang pin.',
  },
  'Or tap the map where your shop is to place the pin.': {
    'fil': 'O i-tap ang mapa kung nasaan ang shop mo para ilagay ang pin.',
    'ceb': 'O i-tap ang mapa kung asa ang imong shop aron ibutang ang pin.',
  },
  'The pin stays on your shop. Drag the map to look around it.': {
    'fil': 'Nananatili ang pin sa shop mo. I-drag ang mapa para tumingin sa paligid.',
    'ceb': 'Magpabilin ang pin sa imong shop. I-drag ang mapa aron motan-aw sa palibot.',
  },
};
