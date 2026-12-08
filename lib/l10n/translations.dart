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
  'Shop picture': {'fil': 'Litrato ng shop', 'ceb': 'Litrato sa shop'},
  'Shown on the shop list and at the top of your shop page.': {
    'fil': 'Makikita sa listahan ng shop at sa itaas ng page ng shop mo.',
    'ceb': 'Makita sa listahan sa shop ug sa ibabaw sa page sa imong shop.',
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
  'Send': {'fil': 'Ipadala', 'ceb': 'Ipadala'},
  'Set as cover': {'fil': 'Gawing cover', 'ceb': 'Himoang cover'},
  'Shop information': {
    'fil': 'Impormasyon ng shop',
    'ceb': 'Impormasyon sa shop',
  },
  'Shop listings': {'fil': 'Mga item sa shop', 'ceb': 'Mga item sa shop'},
  'Shop name': {'fil': 'Pangalan ng shop', 'ceb': 'Ngalan sa shop'},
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
  'Save this location': {
    'fil': 'I-save ang lokasyong ito',
    'ceb': 'I-save kini nga lokasyon',
  },
  'Shop location saved.': {
    'fil': 'Na-save ang lokasyon ng shop.',
    'ceb': 'Na-save ang lokasyon sa shop.',
  },
  'Could not save the shop location:': {
    'fil': 'Hindi ma-save ang lokasyon ng shop:',
    'ceb': 'Dili ma-save ang lokasyon sa shop:',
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
  'Menu': {'fil': 'Menu', 'ceb': 'Menu'},
  'Online': {'fil': 'Online', 'ceb': 'Online'},
  'Offline': {'fil': 'Offline', 'ceb': 'Offline'},
  'Settings': {'fil': 'Mga setting', 'ceb': 'Mga setting'},
  'Signed in as {name}': {
    'fil': 'Naka-sign in bilang {name}',
    'ceb': 'Naka-sign in isip {name}',
  },
  'Seller dashboard': {
    'fil': 'Dashboard ng nagbebenta',
    'ceb': 'Dashboard sa tigbaligya',
  },
  'Manage your shop and items': {
    'fil': 'Pamahalaan ang iyong shop at mga item',
    'ceb': 'Dumala sa imong shop ug mga item',
  },
  'Scan history': {
    'fil': 'Kasaysayan ng pag-scan',
    'ceb': 'Kasaysayan sa pag-scan',
  },
  'Login history': {
    'fil': 'Kasaysayan ng pag-login',
    'ceb': 'Kasaysayan sa pag-login',
  },
  'Date, time, device and place': {
    'fil': 'Petsa, oras, device at lugar',
    'ceb': 'Petsa, oras, device ug lugar',
  },
  'Report a problem': {
    'fil': 'Mag-ulat ng problema',
    'ceb': 'Pag-report og problema',
  },
  'Help': {'fil': 'Tulong', 'ceb': 'Tabang'},
  'About MotoScan': {'fil': 'Tungkol sa MotoScan', 'ceb': 'Bahin sa MotoScan'},
  'Version and developers': {
    'fil': 'Bersyon at mga developer',
    'ceb': 'Bersyon ug mga developer',
  },
  'Log out': {'fil': 'Mag-log out', 'ceb': 'Pag-log out'},
  'You are logged out.': {
    'fil': 'Naka-log out ka na.',
    'ceb': 'Naka-log out na ka.',
  },
  'Clear': {'fil': 'Burahin', 'ceb': 'Panas-a'},
  'Clear scan history?': {
    'fil': 'Burahin ang kasaysayan ng pag-scan?',
    'ceb': 'Panas-on ang kasaysayan sa pag-scan?',
  },
  'This removes every scan from this phone.': {
    'fil': 'Mabubura ang lahat ng scan sa phone na ito.',
    'ceb': 'Mapapas ang tanang scan niini nga phone.',
  },
  'No scans yet. Parts you identify with Scan will show here, even offline.': {
    'fil': 'Wala pang scan. Lalabas dito ang mga piyesang natukoy mo gamit ang Scan, kahit offline.',
    'ceb': 'Wala pay scan. Makita dinhi ang mga piyesa nga imong nailhan gamit ang Scan, bisan offline.',
  },
  'Sign in as a seller to see your login history.': {
    'fil': 'Mag-sign in bilang nagbebenta para makita ang iyong kasaysayan ng pag-login.',
    'ceb': 'Pag-sign in isip tigbaligya aron makita ang imong kasaysayan sa pag-login.',
  },
  'Seller sign in': {
    'fil': 'Mag-sign in bilang nagbebenta',
    'ceb': 'Pag-sign in isip tigbaligya',
  },
  'Could not load your login history. Check your internet and try again.': {
    'fil': 'Hindi ma-load ang iyong kasaysayan ng pag-login. Tingnan ang internet at subukang muli.',
    'ceb': 'Dili ma-load ang imong kasaysayan sa pag-login. Susiha ang internet ug sulayi pag-usab.',
  },
  'No sign-ins recorded yet. Your next sign-in will show here.': {
    'fil': 'Wala pang naitalang pag-sign in. Lalabas dito ang susunod mong pag-sign in.',
    'ceb': 'Wala pay natala nga pag-sign in. Makita dinhi ang sunod nimong pag-sign in.',
  },
  'Location not available': {'fil': 'Walang lokasyon', 'ceb': 'Walay lokasyon'},
  'Latest': {'fil': 'Pinakabago', 'ceb': 'Pinakabag-o'},
  'What went wrong? The MotoScan team reads every report.': {
    'fil': 'Ano ang nangyari? Binabasa ng MotoScan team ang bawat ulat.',
    'ceb': 'Unsay nahitabo? Gibasa sa MotoScan team ang matag report.',
  },
  'Something is not working': {
    'fil': 'May hindi gumagana',
    'ceb': 'Adunay dili molihok',
  },
  'Wrong part or size information': {
    'fil': 'Maling impormasyon ng piyesa o sukat',
    'ceb': 'Sayop nga impormasyon sa piyesa o sukod',
  },
  'A problem with a shop': {
    'fil': 'Problema sa isang shop',
    'ceb': 'Problema sa usa ka shop',
  },
  'Something else': {'fil': 'Iba pa', 'ceb': 'Uban pa'},
  'Describe the problem': {
    'fil': 'Ilarawan ang problema',
    'ceb': 'Ihulagway ang problema',
  },
  'Send report': {'fil': 'Ipadala ang ulat', 'ceb': 'Ipadala ang report'},
  'Please describe the problem in a few words.': {
    'fil': 'Pakilarawan ang problema sa ilang salita.',
    'ceb': 'Palihug ihulagway ang problema sa pipila ka pulong.',
  },
  'Thank you! Your report was sent.': {
    'fil': 'Salamat! Naipadala na ang iyong ulat.',
    'ceb': 'Salamat! Napadala na ang imong report.',
  },
  'Could not send your report. Check your internet and try again.': {
    'fil': 'Hindi maipadala ang iyong ulat. Tingnan ang internet at subukang muli.',
    'ceb': 'Dili mapadala ang imong report. Susiha ang internet ug sulayi pag-usab.',
  },
  'How do I find a part?': {
    'fil': 'Paano ako maghahanap ng piyesa?',
    'ceb': 'Unsaon nako pagpangita og piyesa?',
  },
  'How does Scan work?': {
    'fil': 'Paano gumagana ang Scan?',
    'ceb': 'Giunsa pagtrabaho sa Scan?',
  },
  'Where are the sizes for my motorcycle?': {
    'fil': 'Nasaan ang mga sukat para sa motor ko?',
    'ceb': 'Asa ang mga sukod para sa akong motor?',
  },
  'How do I buy from a shop?': {
    'fil': 'Paano ako bibili sa isang shop?',
    'ceb': 'Unsaon nako pagpalit sa usa ka shop?',
  },
  'What works offline?': {
    'fil': 'Ano ang gumagana kahit offline?',
    'ceb': 'Unsay molihok bisan offline?',
  },
  'I sell parts. How do I list my shop?': {
    'fil': 'Nagbebenta ako ng piyesa. Paano ko ilalagay ang shop ko?',
    'ceb': 'Nagbaligya ko og piyesa. Unsaon nako pagbutang sa akong shop?',
  },
  'Tap a question to see the steps and a picture.': {
    'fil': 'Pindutin ang isang tanong para makita ang mga hakbang at larawan.',
    'ceb':
        'Pindota ang usa ka pangutana aron makita ang mga lakang ug hulagway.',
  },
  'Tap the picture to zoom': {
    'fil': 'Pindutin ang larawan para palakihin',
    'ceb': 'Pindota ang hulagway aron padak-on',
  },
  'Tap the Search button at the top of the home screen.': {
    'fil': 'Pindutin ang Search button sa itaas ng home screen.',
    'ceb': 'Pindota ang Search button sa ibabaw sa home screen.',
  },
  'Type the part name or part number, or tap a category like Engine or Brakes.':
      {
        'fil': 'I-type ang pangalan o numero ng piyesa, o pindutin ang isang kategorya tulad ng Engine o Brakes.',
        'ceb': 'I-type ang ngalan o numero sa piyesa, o pindota ang usa ka kategorya sama sa Engine o Brakes.',
      },
  'Tap a part to see its details.': {
    'fil': 'Pindutin ang isang piyesa para makita ang mga detalye nito.',
    'ceb': 'Pindota ang usa ka piyesa aron makita ang mga detalye niini.',
  },
  'Searching parts works offline.': {
    'fil': 'Gumagana ang paghahanap ng piyesa kahit offline.',
    'ceb': 'Molihok ang pagpangita og piyesa bisan offline.',
  },
  'Tap Scan at the bottom of the screen.': {
    'fil': 'Pindutin ang Scan sa ibaba ng screen.',
    'ceb': 'Pindota ang Scan sa ubos sa screen.',
  },
  'Tap Take a photo, or Upload to use a picture from your phone.': {
    'fil': 'Pindutin ang Kumuha ng litrato, o I-upload para gumamit ng litrato mula sa phone mo.',
    'ceb': 'Pindota ang Pagkuha og litrato, o I-upload aron mogamit og litrato gikan sa imong phone.',
  },
  'Wait a moment and the AI names the part.': {
    'fil': 'Maghintay sandali at papangalanan ng AI ang piyesa.',
    'ceb': 'Paghulat kadiyot ug nganlan sa AI ang piyesa.',
  },
  'Scan needs internet. Your past scans are in Scan history in the menu.': {
    'fil': 'Kailangan ng internet ang Scan. Nasa Kasaysayan ng pag-scan sa menu ang mga nakaraan mong scan.',
    'ceb': 'Nagkinahanglan og internet ang Scan. Anaa sa Kasaysayan sa pag-scan sa menu ang imong mga nangaging scan.',
  },
  'On the home screen, scroll down and tap Sizes.': {
    'fil': 'Sa home screen, mag-scroll pababa at pindutin ang Mga sukat.',
    'ceb': 'Sa home screen, pag-scroll paubos ug pindota ang Mga sukod.',
  },
  'Choose your motorcycle at the top.': {
    'fil': 'Piliin ang motor mo sa itaas.',
    'ceb': 'Pilia ang imong motor sa ibabaw.',
  },
  'Tap a size, like Front tire or Battery, to see a photo.': {
    'fil': 'Pindutin ang isang sukat, tulad ng Front tire o Battery, para makita ang litrato.',
    'ceb': 'Pindota ang usa ka sukod, sama sa Front tire o Battery, aron makita ang litrato.',
  },
  'Sizes work offline.': {
    'fil': 'Gumagana ang mga sukat kahit offline.',
    'ceb': 'Molihok ang mga sukod bisan offline.',
  },
  'Tap Shop at the bottom of the screen.': {
    'fil': 'Pindutin ang Shop sa ibaba ng screen.',
    'ceb': 'Pindota ang Shop sa ubos sa screen.',
  },
  'Pick a shop, then tap the item you want.': {
    'fil': 'Pumili ng shop, saka pindutin ang item na gusto mo.',
    'ceb': 'Pagpili og shop, dayon pindota ang item nga imong gusto.',
  },
  'Scroll down and tap Message seller to ask or order.': {
    'fil': 'Mag-scroll pababa at pindutin ang I-message ang seller para magtanong o umorder.',
    'ceb': 'Pag-scroll paubos ug pindota ang I-message ang seller aron mangutana o mo-order.',
  },
  'Shops need internet.': {
    'fil': 'Kailangan ng internet ang mga shop.',
    'ceb': 'Nagkinahanglan og internet ang mga shop.',
  },
  'With no signal, a black Offline mode bar shows at the top.': {
    'fil': 'Kapag walang signal, may lalabas na itim na Offline mode bar sa itaas.',
    'ceb':
        'Kung walay signal, mogawas ang itom nga Offline mode bar sa ibabaw.',
  },
  'Searching parts, motorcycle sizes, scan history and your saved shop still work.':
      {
        'fil': 'Gumagana pa rin ang paghahanap ng piyesa, mga sukat ng motor, kasaysayan ng pag-scan at ang naka-save mong shop.',
        'ceb': 'Molihok gihapon ang pagpangita og piyesa, mga sukod sa motor, kasaysayan sa pag-scan ug ang imong na-save nga shop.',
      },
  'Shops, messages, Scan and the seller dashboard come back when you are online again.':
      {
        'fil': 'Babalik ang mga shop, mensahe, Scan at dashboard ng nagbebenta kapag online ka na ulit.',
        'ceb': 'Mobalik ang mga shop, mensahe, Scan ug dashboard sa tigbaligya kung online ka na usab.',
      },
  'Open the menu and tap Seller dashboard.': {
    'fil': 'Buksan ang menu at pindutin ang Dashboard ng nagbebenta.',
    'ceb': 'Ablihi ang menu ug pindota ang Dashboard sa tigbaligya.',
  },
  'Tap Create owner account and fill in your details.': {
    'fil': 'Pindutin ang Create owner account at ilagay ang mga detalye mo.',
    'ceb': 'Pindota ang Create owner account ug isulat ang imong mga detalye.',
  },
  'Add your shop details, picture, location and items.': {
    'fil': 'Idagdag ang detalye, litrato, lokasyon at mga item ng shop mo.',
    'ceb': 'Idugang ang detalye, litrato, lokasyon ug mga item sa imong shop.',
  },
  'The seller dashboard needs internet.': {
    'fil': 'Kailangan ng internet ang dashboard ng nagbebenta.',
    'ceb': 'Nagkinahanglan og internet ang dashboard sa tigbaligya.',
  },
  'Profile & sign-in': {
    'fil': 'Profile at pag-sign in',
    'ceb': 'Profile ug pag-sign in',
  },
  'Danger zone': {'fil': 'Mapanganib na bahagi', 'ceb': 'Delikado nga bahin'},
  'Seller account': {'fil': 'Seller account', 'ceb': 'Seller account'},
  'Change the name shown in the menu.': {
    'fil': 'Palitan ang pangalang makikita sa menu.',
    'ceb': 'Usba ang ngalan nga makita sa menu.',
  },
  'Use a password only you know.': {
    'fil': 'Gumamit ng password na ikaw lang ang nakakaalam.',
    'ceb': 'Gamita ang password nga ikaw ra ang nasayod.',
  },
  'When and where your seller account was signed in. Only the town is saved, never your exact location. See a device you do not know? Log it out, then change your password.':
      {
        'fil': 'Kailan at saan nag-sign in ang iyong seller account. Bayan lang ang sine-save, hindi ang eksaktong lokasyon mo. May device na hindi mo kilala? I-log out ito, saka palitan ang password mo.',
        'ceb': 'Kanus-a ug asa nag-sign in ang imong seller account. Lungsod lang ang gi-save, dili ang eksaktong lokasyon nimo. Naay device nga wala nimo mailhi? I-log out kini, dayon usba ang imong password.',
      },
  'Log out all other devices': {
    'fil': 'I-log out ang lahat ng ibang device',
    'ceb': 'I-log out ang tanang ubang device',
  },
  'Log out this device?': {
    'fil': 'I-log out ang device na ito?',
    'ceb': 'I-log out kining device?',
  },
  'It is signed out of your seller account the next time MotoScan is open there with internet.':
      {
        'fil': 'Masa-sign out ito sa seller account mo sa susunod na bukas ang MotoScan doon na may internet.',
        'ceb': 'Ma-sign out kini sa imong seller account sa sunod nga abli ang MotoScan didto nga naay internet.',
      },
  'Log out all other devices?': {
    'fil': 'I-log out ang lahat ng ibang device?',
    'ceb': 'I-log out ang tanang ubang device?',
  },
  'Every device except this one is signed out of your seller account. This device stays signed in.':
      {
        'fil': 'Masa-sign out sa seller account mo ang lahat ng device maliban dito. Mananatiling naka-sign in ang device na ito.',
        'ceb': 'Ma-sign out sa imong seller account ang tanang device gawas niini. Magpabiling naka-sign in kining device.',
      },
  'That device is logged out.': {
    'fil': 'Naka-log out na ang device na iyon.',
    'ceb': 'Naka-log out na kadtong device.',
  },
  'All other devices are logged out.': {
    'fil': 'Naka-log out na ang lahat ng ibang device.',
    'ceb': 'Naka-log out na ang tanang ubang device.',
  },
  'Could not log out that device. Check your internet and try again.': {
    'fil': 'Hindi ma-log out ang device na iyon. Tingnan ang internet at subukang muli.',
    'ceb': 'Dili ma-log out kadtong device. Susiha ang internet ug sulayi pag-usab.',
  },
  'This device': {'fil': 'Ang device na ito', 'ceb': 'Kining device'},
  'Logged out': {'fil': 'Naka-log out', 'ceb': 'Naka-log out'},
  'Device': {'fil': 'Device', 'ceb': 'Device'},
  'You were logged out from another device.': {
    'fil': 'Na-log out ka mula sa ibang device.',
    'ceb': 'Gi-log out ka gikan sa laing device.',
  },
  'Chat settings': {'fil': 'Mga setting ng chat', 'ceb': 'Mga setting sa chat'},
  'Pin chat': {'fil': 'I-pin ang chat', 'ceb': 'I-pin ang chat'},
  'Unpin chat': {'fil': 'I-unpin ang chat', 'ceb': 'I-unpin ang chat'},
  'Block account': {'fil': 'I-block ang account', 'ceb': 'I-block ang account'},
  'Unblock account': {
    'fil': 'I-unblock ang account',
    'ceb': 'I-unblock ang account',
  },
  'Delete chat': {'fil': 'Burahin ang chat', 'ceb': 'Papasa ang chat'},
  'Blocked': {'fil': 'Naka-block', 'ceb': 'Naka-block'},
  'Unblock': {'fil': 'I-unblock', 'ceb': 'I-unblock'},
  'Block': {'fil': 'I-block', 'ceb': 'I-block'},
  'Delete this chat?': {
    'fil': 'Burahin ang chat na ito?',
    'ceb': 'Papason kining chat?',
  },
  'The chat and its messages are removed from this device. The other person still has their copy, and a new message brings the chat back.':
      {
        'fil': 'Aalisin ang chat at mga mensahe nito sa device na ito. May kopya pa rin ang kausap mo, at babalik ang chat kapag may bagong mensahe.',
        'ceb': 'Tangtangon ang chat ug mga mensahe niini sa kining device. Naa gihapoy kopya ang imong kaistorya, ug mobalik ang chat kung naay bag-ong mensahe.',
      },
  'Chat deleted.': {
    'fil': 'Nabura na ang chat.',
    'ceb': 'Napapas na ang chat.',
  },
  'Block this account?': {
    'fil': 'I-block ang account na ito?',
    'ceb': 'I-block kining account?',
  },
  'They can no longer send you messages in this chat, and you cannot message them. You can unblock them any time.':
      {
        'fil': 'Hindi na sila makakapagpadala ng mensahe sa iyo sa chat na ito, at hindi mo rin sila mame-message. Puwede mo silang i-unblock kahit kailan.',
        'ceb': 'Dili na sila makapadala og mensahe kanimo sa kining chat, ug dili pud ka maka-message kanila. Mahimo nimo silang i-unblock bisan kanus-a.',
      },
  'Account blocked.': {
    'fil': 'Na-block na ang account.',
    'ceb': 'Na-block na ang account.',
  },
  'Account unblocked.': {
    'fil': 'Na-unblock na ang account.',
    'ceb': 'Na-unblock na ang account.',
  },
  'Could not block. Check your connection and try again.': {
    'fil': 'Hindi ma-block. Tingnan ang koneksyon at subukang muli.',
    'ceb': 'Dili ma-block. Susiha ang koneksyon ug sulayi pag-usab.',
  },
  'Could not unblock. Check your connection and try again.': {
    'fil': 'Hindi ma-unblock. Tingnan ang koneksyon at subukang muli.',
    'ceb': 'Dili ma-unblock. Susiha ang koneksyon ug sulayi pag-usab.',
  },
  'You blocked this account. Unblock to send messages.': {
    'fil': 'Na-block mo ang account na ito. I-unblock para makapagpadala ng mensahe.',
    'ceb':
        'Imong gi-block kining account. I-unblock aron makapadala og mensahe.',
  },
  'You cannot send messages in this chat.': {
    'fil': 'Hindi ka makakapagpadala ng mensahe sa chat na ito.',
    'ceb': 'Dili ka makapadala og mensahe sa kining chat.',
  },
  'Mechanic available': {'fil': 'May mekaniko', 'ceb': 'Naay mekaniko'},
  'Mechanic available · repairs and fitting done here': {
    'fil': 'May mekaniko · dito na rin nagpapaayos at nagpapakabit',
    'ceb': 'Naay mekaniko · diri na pud magpaayo ug magpataod',
  },
  'We have a mechanic': {'fil': 'May mekaniko kami', 'ceb': 'Naa mi mekaniko'},
  'Buyers see that your shop also repairs motorcycles and fits parts.': {
    'fil': 'Makikita ng mga mamimili na nag-aayos din ng motor at nagkakabit ng piyesa ang shop mo.',
    'ceb': 'Makita sa mga pumapalit nga nag-ayo pud og motor ug nagtaod og piyesa ang imong shop.',
  },
  'Security or account problem': {
    'fil': 'Problema sa seguridad o account',
    'ceb': 'Problema sa seguridad o account',
  },
  'Privacy & security': {
    'fil': 'Privacy at seguridad',
    'ceb': 'Privacy ug seguridad',
  },
  'Account activity': {
    'fil': 'Aktibidad ng account',
    'ceb': 'Kalihokan sa account',
  },
  'Changes to your account and shop': {
    'fil': 'Mga pagbabago sa account at shop mo',
    'ceb': 'Mga kausaban sa imong account ug shop',
  },
  'Admin review': {'fil': 'Admin review', 'ceb': 'Admin review'},
  'Reports and sellers': {
    'fil': 'Mga ulat at nagbebenta',
    'ceb': 'Mga report ug tigbaligya',
  },
  'Please read this before you use a seller account.': {
    'fil': 'Pakibasa ito bago gumamit ng seller account.',
    'ceb': 'Palihog basaha kini sa dili pa mogamit og seller account.',
  },
  'What MotoScan keeps': {
    'fil': 'Ano ang iniingatan ng MotoScan',
    'ceb': 'Unsay gitipigan sa MotoScan',
  },
  'Sellers: your name, email, shop details and items. Your email is never shown to buyers.':
      {
        'fil': 'Mga nagbebenta: pangalan, email, detalye ng shop at mga item mo. Hindi kailanman ipinapakita ang email mo sa mga mamimili.',
        'ceb': 'Mga tigbaligya: imong ngalan, email, detalye sa shop ug mga item. Dili gyud ipakita ang imong email sa mga pumapalit.',
      },
  'Each seller sign-in: the time, the device and the town only, never your exact location.':
      {
        'fil': 'Bawat sign-in ng nagbebenta: oras, device at bayan lang, hindi ang eksaktong lokasyon mo.',
        'ceb': 'Matag sign-in sa tigbaligya: oras, device ug lungsod lang, dili ang eksaktong lokasyon nimo.',
      },
  'Buyers: the name you type for chat and your messages with shops. Buyers need no account.':
      {
        'fil': 'Mga mamimili: ang pangalang tina-type mo sa chat at ang mga mensahe mo sa mga shop. Hindi kailangan ng account ng mamimili.',
        'ceb': 'Mga pumapalit: ang ngalan nga imong i-type sa chat ug imong mga mensahe sa mga shop. Dili kinahanglan og account ang pumapalit.',
      },
  'Scan history and pinned or deleted chats stay on your phone.': {
    'fil': 'Nananatili sa phone mo ang kasaysayan ng pag-scan at mga naka-pin o binurang chat.',
    'ceb': 'Magpabilin sa imong phone ang kasaysayan sa pag-scan ug mga na-pin o napapas nga chat.',
  },
  'Your part in keeping your account safe': {
    'fil': 'Ang bahagi mo sa pag-iingat ng account mo',
    'ceb': 'Imong bahin sa pag-amping sa imong account',
  },
  'Use a password that only you know, and do not share it with anyone, even someone who says they are from MotoScan.':
      {
        'fil': 'Gumamit ng password na ikaw lang ang nakakaalam, at huwag itong ibigay kahit kanino, kahit sa nagsasabing taga-MotoScan sila.',
        'ceb': 'Gamita ang password nga ikaw ra ang nasayod, ug ayaw kini ihatag bisan kinsa, bisan sa moingon nga taga-MotoScan sila.',
      },
  'Log out after using a shared or borrowed phone.': {
    'fil': 'Mag-log out pagkatapos gumamit ng phone na hiram o pinaghahatian.',
    'ceb': 'Pag-log out human mogamit og hinulaman o gipaambit nga phone.',
  },
  'Check Login history now and then. Log out any device you do not know, then change your password.':
      {
        'fil': 'Tingnan paminsan-minsan ang Kasaysayan ng pag-login. I-log out ang device na hindi mo kilala, saka palitan ang password mo.',
        'ceb': 'Susiha usahay ang Kasaysayan sa pag-login. I-log out ang device nga wala nimo mailhi, dayon usba ang imong password.',
      },
  'Do not send passwords, PINs or payment codes in chat.': {
    'fil': 'Huwag magpadala ng password, PIN o payment code sa chat.',
    'ceb': 'Ayaw pagpadala og password, PIN o payment code sa chat.',
  },
  'Only list items you really sell, with true prices and photos.': {
    'fil': 'Ilista lang ang mga item na talagang ibinebenta mo, na may totoong presyo at litrato.',
    'ceb': 'Ilista lang ang mga item nga tinuod nimong gibaligya, nga adunay tinuod nga presyo ug litrato.',
  },
  'How MotoScan protects you': {
    'fil': 'Paano ka pinoprotektahan ng MotoScan',
    'ceb': 'Giunsa ka pagpanalipod sa MotoScan',
  },
  'Passwords are kept by Firebase Authentication. The team cannot see them.': {
    'fil': 'Ang mga password ay iniingatan ng Firebase Authentication. Hindi ito nakikita ng team.',
    'ceb': 'Ang mga password gitipigan sa Firebase Authentication. Dili kini makita sa team.',
  },
  'Everything is sent over a secure (HTTPS) connection.': {
    'fil': 'Lahat ay ipinapadala sa ligtas na (HTTPS) koneksyon.',
    'ceb': 'Tanan gipadala sa luwas nga (HTTPS) koneksyon.',
  },
  'Only you can change your shop, items and account.': {
    'fil': 'Ikaw lang ang makakapagbago ng shop, mga item at account mo.',
    'ceb': 'Ikaw ra ang makausab sa imong shop, mga item ug account.',
  },
  'You can block an account in chat, and delete your account any time in Account & security.':
      {
        'fil': 'Puwede kang mag-block ng account sa chat, at burahin ang account mo kahit kailan sa Account at seguridad.',
        'ceb': 'Mahimo kang mo-block og account sa chat, ug papason ang imong account bisan kanus-a sa Account ug seguridad.',
      },
  'See something wrong?': {
    'fil': 'May napansin kang mali?',
    'ceb': 'Naa kay nakitang sayop?',
  },
  'If you think someone else used your account, or you see a scam or a fake shop, tell the team right away. Choose "Security or account problem".':
      {
        'fil': 'Kung sa tingin mo ay may ibang gumamit ng account mo, o may nakita kang scam o pekeng shop, sabihin agad sa team. Piliin ang "Problema sa seguridad o account".',
        'ceb': 'Kung sa imong hunahuna naay laing migamit sa imong account, o nakakita ka og scam o peke nga shop, sultihi dayon ang team. Pilia ang "Problema sa seguridad o account".',
      },
  'Important changes to your account and shop. See something you did not do? Change your password and report it.':
      {
        'fil': 'Mahahalagang pagbabago sa account at shop mo. May nakita kang hindi mo ginawa? Palitan ang password mo at i-report ito.',
        'ceb': 'Importanteng mga kausaban sa imong account ug shop. Naay nakita nga dili ikaw ang nagbuhat? Usba ang imong password ug i-report kini.',
      },
  'Sign in as a seller to see your account activity.': {
    'fil': 'Mag-sign in bilang nagbebenta para makita ang aktibidad ng account mo.',
    'ceb': 'Pag-sign in isip tigbaligya aron makita ang kalihokan sa imong account.',
  },
  'Could not load the activity. Check your internet and try again.': {
    'fil':
        'Hindi ma-load ang aktibidad. Tingnan ang internet at subukang muli.',
    'ceb':
        'Dili ma-load ang kalihokan. Susiha ang internet ug sulayi pag-usab.',
  },
  'Nothing recorded yet. Changes you make will show here.': {
    'fil': 'Wala pang naitala. Makikita rito ang mga pagbabagong gagawin mo.',
    'ceb': 'Wala pay natala. Makita dinhi ang mga kausaban nga imong buhaton.',
  },
  'Account created': {'fil': 'Nagawa ang account', 'ceb': 'Nahimo ang account'},
  'Name changed': {'fil': 'Napalitan ang pangalan', 'ceb': 'Nausab ang ngalan'},
  'Password changed': {
    'fil': 'Napalitan ang password',
    'ceb': 'Nausab ang password',
  },
  'Another device logged out': {
    'fil': 'Na-log out ang ibang device',
    'ceb': 'Na-log out ang laing device',
  },
  'Shop details saved': {
    'fil': 'Na-save ang detalye ng shop',
    'ceb': 'Na-save ang detalye sa shop',
  },
  'Item added': {'fil': 'Nadagdag ang item', 'ceb': 'Nadugang ang item'},
  'Item edited': {'fil': 'Na-edit ang item', 'ceb': 'Na-edit ang item'},
  'Item deleted': {'fil': 'Nabura ang item', 'ceb': 'Napapas ang item'},
  'I have read Privacy & security and will keep my account safe.': {
    'fil': 'Nabasa ko ang Privacy at seguridad at iingatan ko ang account ko.',
    'ceb': 'Nabasa nako ang Privacy ug seguridad ug ampingan nako ang akong account.',
  },
  'Read Privacy & security': {
    'fil': 'Basahin ang Privacy at seguridad',
    'ceb': 'Basaha ang Privacy ug seguridad',
  },
  'Please read and accept Privacy & security first.': {
    'fil': 'Pakibasa at tanggapin muna ang Privacy at seguridad.',
    'ceb': 'Palihog basaha ug dawata una ang Privacy ug seguridad.',
  },
  'This seller account has been switched off. Contact the MotoScan team.': {
    'fil': 'Na-switch off ang seller account na ito. Makipag-ugnayan sa MotoScan team.',
    'ceb': 'Gi-switch off kining seller account. Kontaka ang MotoScan team.',
  },
  'Only an admin can open this page.': {
    'fil': 'Admin lang ang makakapagbukas ng page na ito.',
    'ceb': 'Admin ra ang makaabli niining page.',
  },
  'Find motorcycle parts that fit, check sizes, and buy from local shops.': {
    'fil': 'Maghanap ng piyesang sakto sa motor mo, tingnan ang mga sukat, at bumili sa mga lokal na shop.',
    'ceb': 'Pangitag piyesa nga haom sa imong motor, susiha ang mga sukod, ug palit sa mga lokal nga shop.',
  },
  'Version': {'fil': 'Bersyon', 'ceb': 'Bersyon'},
  'Developers': {'fil': 'Mga developer', 'ceb': 'Mga developer'},
  'Capstone project': {'fil': 'Capstone project', 'ceb': 'Capstone project'},
  'Made by the Byte & Bite team as a capstone project.': {
    'fil': 'Ginawa ng Byte & Bite team bilang capstone project.',
    'ceb': 'Gihimo sa Byte & Bite team isip capstone project.',
  },
  'Open-source licenses': {
    'fil': 'Mga open-source na lisensya',
    'ceb': 'Mga open-source nga lisensya',
  },
  'Support': {'fil': 'Suporta', 'ceb': 'Suporta'},
  'Account & security': {
    'fil': 'Account at seguridad',
    'ceb': 'Account ug seguridad',
  },
  'Profile, nickname, password': {
    'fil': 'Profile, palayaw, password',
    'ceb': 'Profile, angga, password',
  },
  'Edit profile': {'fil': 'I-edit ang profile', 'ceb': 'I-edit ang profile'},
  'Change nickname': {'fil': 'Palitan ang palayaw', 'ceb': 'Ilisan ang angga'},
  'Change password': {
    'fil': 'Palitan ang password',
    'ceb': 'Ilisan ang password',
  },
  'Delete account': {
    'fil': 'Burahin ang account',
    'ceb': 'Panason ang account',
  },
  'Delete account?': {
    'fil': 'Burahin ang account?',
    'ceb': 'Panason ang account?',
  },
  'Removes your shop, items and account for good.': {
    'fil': 'Tuluyang buburahin ang iyong shop, mga item at account.',
    'ceb': 'Tangtangon sa hingpit ang imong shop, mga item ug account.',
  },
  'This deletes your shop, all its items, your nickname and your account. It cannot be undone. Type your password to confirm.':
      {
        'fil': 'Buburahin nito ang iyong shop, lahat ng item, palayaw at account mo. Hindi na ito maibabalik. I-type ang password mo para kumpirmahin.',
        'ceb': 'Panason niini ang imong shop, tanang item, angga ug account nimo. Dili na kini mabalik. I-type ang imong password aron kumpirmahon.',
      },
  'Sign in as a seller to manage your account.': {
    'fil': 'Mag-sign in bilang nagbebenta para pamahalaan ang iyong account.',
    'ceb': 'Pag-sign in isip tigbaligya aron madumala ang imong account.',
  },
  'Not set': {'fil': 'Wala pa', 'ceb': 'Wala pa'},
  'Nickname': {'fil': 'Palayaw', 'ceb': 'Angga'},
  'Shown in the menu, e.g. "Signed in as Kian".': {
    'fil': 'Makikita sa menu, hal. "Naka-sign in bilang Kian".',
    'ceb': 'Makita sa menu, pananglitan "Naka-sign in isip Kian".',
  },
  'Current password': {
    'fil': 'Kasalukuyang password',
    'ceb': 'Karon nga password',
  },
  'New password': {'fil': 'Bagong password', 'ceb': 'Bag-ong password'},
  'Confirm new password': {
    'fil': 'Kumpirmahin ang bagong password',
    'ceb': 'Kumpirmaha ang bag-ong password',
  },
  'The new passwords do not match.': {
    'fil': 'Hindi magkatugma ang mga bagong password.',
    'ceb': 'Dili managsama ang mga bag-ong password.',
  },
  'Your profile was saved.': {
    'fil': 'Na-save ang iyong profile.',
    'ceb': 'Na-save ang imong profile.',
  },
  'Your nickname was saved.': {
    'fil': 'Na-save ang iyong palayaw.',
    'ceb': 'Na-save ang imong angga.',
  },
  'Your password was changed.': {
    'fil': 'Napalitan na ang iyong password.',
    'ceb': 'Nailisan na ang imong password.',
  },
  'Your account was deleted.': {
    'fil': 'Nabura na ang iyong account.',
    'ceb': 'Napapas na ang imong account.',
  },
  'The password is wrong.': {
    'fil': 'Mali ang password.',
    'ceb': 'Sayop ang password.',
  },
  'Choose a stronger password.': {
    'fil': 'Pumili ng mas matibay na password.',
    'ceb': 'Pagpili og mas lig-on nga password.',
  },
  'Please log out, sign in again, then try.': {
    'fil': 'Mag-log out, mag-sign in ulit, saka subukan.',
    'ceb': 'Pag-log out, pag-sign in pag-usab, dayon sulayi.',
  },
  'Too many tries. Wait a moment and try again.': {
    'fil': 'Masyadong maraming subok. Maghintay sandali at subukang muli.',
    'ceb': 'Daghan na kaayong pagsulay. Paghulat kadiyot ug sulayi pag-usab.',
  },
  'No internet. Connect and try again.': {
    'fil': 'Walang internet. Kumonekta at subukang muli.',
    'ceb': 'Walay internet. Pagkonektar ug sulayi pag-usab.',
  },
  'Something went wrong. Try again.': {
    'fil': 'May nagkamali. Subukang muli.',
    'ceb': 'Adunay sayop. Sulayi pag-usab.',
  },
};
