import 'package:latlong2/latlong.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../data/number_input.dart';
import '../data/price_format.dart';
import '../data/shop_store.dart';
import '../theme/app_theme.dart';
import '../widgets/offline_widgets.dart';
import '../widgets/load_error_banner.dart';
import '../data/item_parts.dart';
import '../data/item_specs.dart';
import '../widgets/motorcycle_checklist.dart';
import '../widgets/skeleton.dart';
import 'add_item_page.dart';
import 'chat_pages.dart';
import '../l10n/app_text.dart';
import '../data/sort_az.dart';
import '../widgets/shop_map.dart';

/// Form validator for fields that must not be blank.
String? _requiredField(String? value, String label) {
  if (value == null || value.trim().isEmpty) return '$label is required.';
  return null;
}

class ShopOwnerDashboardPage extends StatefulWidget {
  const ShopOwnerDashboardPage({
    required this.store,
    required this.ownerEmail,
    required this.onDone,
    this.pickPhotos,
    this.imageForUrl,
    this.specRows,
    this.locate,
    super.key,
  });

  final ShopStore store;
  final String ownerEmail;
  final VoidCallback onDone;

  /// Overrides for the Add Item page; tests pass these to avoid loading
  /// assets, the network and the device photo picker.
  final ItemPhotoPicker? pickPhotos;
  final UrlImageBuilder? imageForUrl;
  final List<ItemSpecRow>? specRows;

  /// Finds the phone's position for "Use my current location"; swappable
  /// for tests.
  final Future<LatLng> Function()? locate;

  @override
  State<ShopOwnerDashboardPage> createState() => _ShopOwnerDashboardPageState();
}

class _ShopOwnerDashboardPageState extends State<ShopOwnerDashboardPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _locationController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _contactController;
  late final TextEditingController _marketplaceController;

  bool _saving = false;
  bool _loadingShop = false;
  bool _sendingVerification = false;
  bool _checkingVerification = false;
  String? _loadError;
  String _savedSignature = '';
  final _productsKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    final shop = widget.store.shopForOwner(widget.ownerEmail);
    _nameController = TextEditingController(text: shop?.name ?? '');
    _locationController = TextEditingController(text: shop?.location ?? '');
    _descriptionController = TextEditingController(
      text: shop?.description ?? '',
    );
    _contactController = TextEditingController(text: shop?.contact ?? '');
    _marketplaceController = TextEditingController(
      text: shop?.marketplaceUrl ?? '',
    );
    _savedSignature = _currentSignature;
    if (shop == null && widget.store.isCloudConnected) {
      _loadExistingShop();
    }
  }

  String get _currentSignature => [
    _nameController.text,
    _locationController.text,
    _descriptionController.text,
    _contactController.text,
    _marketplaceController.text,
  ].map((value) => value.trim()).join('\u0000');

  bool get _hasUnsavedChanges => _currentSignature != _savedSignature;

  Future<void> _loadExistingShop() async {
    setState(() {
      _loadingShop = true;
      _loadError = null;
    });
    try {
      final shop = await widget.store.loadShopForOwner(widget.ownerEmail);
      if (!mounted) return;
      if (shop != null) {
        if (_nameController.text.isEmpty) _nameController.text = shop.name;
        if (_locationController.text.isEmpty) {
          _locationController.text = shop.location;
        }
        if (_descriptionController.text.isEmpty) {
          _descriptionController.text = shop.description;
        }
        if (_contactController.text.isEmpty) {
          _contactController.text = shop.contact;
        }
        if (_marketplaceController.text.isEmpty) {
          _marketplaceController.text = shop.marketplaceUrl;
        }
      }
      _savedSignature = _currentSignature;
    } catch (error) {
      if (mounted) {
        setState(() => _loadError = _describeError(error));
        _showError(error, action: 'load your shop');
      }
    } finally {
      if (mounted) setState(() => _loadingShop = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    _contactController.dispose();
    _marketplaceController.dispose();
    super.dispose();
  }

  Future<bool> _saveShopDetails() async {
    if (!(_formKey.currentState?.validate() ?? false)) return false;
    setState(() => _saving = true);
    try {
      await widget.store.saveShop(
        ownerEmail: widget.ownerEmail,
        name: _nameController.text,
        location: _locationController.text,
        description: _descriptionController.text,
        contact: _contactController.text,
        marketplaceUrl: _marketplaceController.text,
      );
      // Show the cleaned-up links that were saved.
      final saved = widget.store.shopForOwner(widget.ownerEmail);
      if (saved != null) {
        _marketplaceController.text = saved.marketplaceUrl;
        _contactController.text = saved.contact;
      }
      _savedSignature = _currentSignature;
      return true;
    } catch (error) {
      if (mounted) _showError(error);
      return false;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// The shop must exist before a picture or pin can be added: saves the
  /// details (name and location are checked) when it is new.
  Future<bool> _ensureShopSaved() async {
    if (widget.store.shopForOwner(widget.ownerEmail) != null) return true;
    final saved = await _saveShopDetails();
    if (!saved && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: AppText('Fill in the shop name and location first.'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
    return saved;
  }

  /// What is still missing: the shop picture and the map pin are required
  /// (the name and location are checked by the form).
  List<String> get _missingRequired {
    final shop = widget.store.shopForOwner(widget.ownerEmail);
    return [
      if (widget.store.canUploadPhotos && !(shop?.hasBanner ?? false))
        tr('Shop picture'),
      if (!(shop?.hasLocation ?? false)) tr('Shop location'),
    ];
  }

  /// False (and tells the seller what to add) when the shop is incomplete.
  bool _checkRequired() {
    final missing = _missingRequired;
    if (missing.isEmpty) return true;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${tr('Please add:')} ${missing.join(', ')}'),
        backgroundColor: AppColors.danger,
      ),
    );
    return false;
  }

  void _showError(Object error, {String action = 'save changes'}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Could not $action: ${_describeError(error)}'),
        backgroundColor: AppColors.danger,
      ),
    );
  }

  String _describeError(Object error) {
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return 'You do not have permission to change this shop.';
        case 'unauthenticated':
          return 'Your session expired. Sign in again.';
        case 'unavailable':
          return 'The service is unreachable. Check your connection and retry.';
        case 'deadline-exceeded':
          return 'The request timed out. Try again.';
        case 'failed-precondition':
          return 'The shop data is not ready yet. Refresh and try again.';
        case 'resource-exhausted':
          return 'Too many requests right now. Try again shortly.';
      }
      return error.message ?? error.code;
    }
    if (error is ArgumentError) {
      return error.message?.toString() ?? 'Some shop details are invalid.';
    }
    if (error is StateError) return error.message;
    return error.toString();
  }

  Future<void> _handleBack() async {
    if (_saving) return;
    if (!_hasUnsavedChanges) {
      Navigator.of(context).pop();
      return;
    }
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const AppText('Discard changes?'),
        content: const AppText(
          'Your shop details have unsaved changes. Leave without saving?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const AppText('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const AppText('Discard'),
          ),
        ],
      ),
    );
    if (!mounted || discard != true) return;
    Navigator.of(context).pop();
  }

  Future<void> _confirmDone() async {
    final save = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const AppText('Save shop changes?'),
        content: const AppText(
          'Save your shop details and return to the shop, or go back to keep editing.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const AppText('Back to editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const AppText('Save and view shop'),
          ),
        ],
      ),
    );
    if (!mounted || save != true) return;
    if (!await _saveShopDetails()) return;
    if (!mounted || !_checkRequired()) return;
    widget.onDone();
  }

  Future<void> _addProduct() async {
    if (widget.store.shopForOwner(widget.ownerEmail) == null) {
      if (!await _saveShopDetails()) return;
    }
    if (!mounted || !_checkRequired()) return;
    final item = await Navigator.of(context).push<AddItemResult>(
      MaterialPageRoute(
        builder: (_) => AddItemPage(
          pickPhotos: widget.pickPhotos,
          imageForUrl: widget.imageForUrl,
          specRows: widget.specRows,
          canUploadPhotos: widget.store.canUploadPhotos,
        ),
      ),
    );
    if (!mounted || item == null) return;
    setState(() => _saving = true);
    var posted = false;
    try {
      // Keep the seller's order: uploads are stored, pasted links are used
      // as they are. The first photo is the cover.
      final urls = [
        for (final photo in item.photos)
          photo.url ??
              await widget.store.uploadProductPhoto(
                ownerEmail: widget.ownerEmail,
                photo: photo.upload!,
              ),
      ];
      await widget.store.addProduct(
        ownerEmail: widget.ownerEmail,
        name: item.name,
        category: item.category,
        part: item.part,
        isCustomPart: item.isCustomPart,
        brand: item.brand,
        condition: item.condition,
        description: item.description,
        price: item.price,
        quantity: item.quantity,
        imageUrl: urls.isEmpty ? '' : urls.first,
        photoUrls: urls.skip(1).toList(),
        motorcycles: item.motorcycles,
        fitsAll: item.fitsAll,
        specLabel: item.specLabel,
        specs: item.specs,
      );
      posted = true;
    } catch (error) {
      if (mounted) _showError(error, action: 'post your item');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
    if (!posted || !mounted) return;
    final addAnother = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: AppColors.success),
        title: const AppText('Item posted!'),
        content: Text('"${item.name}" is now listed in your shop.'),
        actions: [
          TextButton(
            key: const ValueKey('posted-add-another'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const AppText('Add another item'),
          ),
          FilledButton(
            key: const ValueKey('posted-view-items'),
            onPressed: () => Navigator.of(context).pop(false),
            child: const AppText('View my items'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (addAnother == true) {
      await _addProduct();
      return;
    }
    // Bring the product list into view.
    final products = _productsKey.currentContext;
    if (products != null && products.mounted) {
      await Scrollable.ensureVisible(
        products,
        duration: const Duration(milliseconds: 300),
      );
    }
  }

  Future<void> _editProduct(ShopProduct product) async {
    final result = await showModalBottomSheet<_ProductDetails>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _EditProductSheet(
        product: product,
        specRows: widget.specRows,
        pickPhotos: widget.pickPhotos,
        canUploadPhotos: widget.store.canUploadPhotos,
      ),
    );
    if (!mounted || result == null) return;
    try {
      final newPhoto = result.newPhoto;
      final imageUrl = newPhoto == null
          ? result.imageUrl
          : await widget.store.uploadProductPhoto(
              ownerEmail: widget.ownerEmail,
              photo: newPhoto,
            );
      await widget.store.updateProduct(
        ownerEmail: widget.ownerEmail,
        productId: product.id,
        name: result.name,
        category: result.category,
        description: result.description,
        price: result.price,
        quantity: result.quantity,
        imageUrl: imageUrl,
        brand: result.brand,
        condition: result.condition,
        motorcycles: result.motorcycles,
        fitsAll: result.fitsAll,
        specs: result.specs,
      );
    } catch (error) {
      if (mounted) _showError(error);
    }
  }

  Future<void> _deleteProduct(ShopProduct product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const AppText('Delete product?'),
        content: Text(
          'Remove “${product.name}” from your shop? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const AppText('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const AppText('Delete'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    try {
      await widget.store.deleteProduct(
        ownerEmail: widget.ownerEmail,
        productId: product.id,
      );
    } catch (error) {
      if (mounted) _showError(error, action: 'delete the product');
    }
  }

  Future<void> _deleteShop() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const AppText('Delete shop?'),
        content: const AppText(
          'Delete your shop profile and all of its products? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const AppText('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const AppText('Delete shop'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    try {
      await widget.store.deleteShop(ownerEmail: widget.ownerEmail);
      if (!mounted) return;
      widget.onDone();
    } catch (error) {
      if (mounted) _showError(error, action: 'delete your shop');
    }
  }

  Future<void> _sendVerificationEmail() async {
    setState(() => _sendingVerification = true);
    try {
      await widget.store.sendEmailVerification();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Verification email sent to ${widget.ownerEmail}.'),
        ),
      );
    } catch (error) {
      if (mounted) _showError(error, action: 'send the verification email');
    } finally {
      if (mounted) setState(() => _sendingVerification = false);
    }
  }

  Future<void> _checkVerification() async {
    setState(() => _checkingVerification = true);
    try {
      await widget.store.refreshOwnerAccount();
      if (!mounted) return;
      final verified = widget.store.isEmailVerified;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            verified ? 'Email verified. Your owner account is fully set up.' : 'Email is not verified yet. Open the link in your inbox and try again.',
          ),
        ),
      );
    } catch (error) {
      if (mounted) _showError(error, action: 'check your email verification');
    } finally {
      if (mounted) setState(() => _checkingVerification = false);
    }
  }

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const AppText('Sign out?'),
        content: const AppText(
          'You will need to sign in again to manage your shop.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const AppText('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const AppText('Sign out'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await widget.store.signOut();
    if (mounted) widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        leading: IconButton(
          tooltip: tr('Back to owner sign in'),
          onPressed: _saving ? null : _handleBack,
          icon: const Icon(Icons.arrow_back),
        ),
        title: const AppText('Manage your shop'),
        backgroundColor: AppColors.paper,
        actions: [
          IconButton(
            tooltip: tr('Sign out'),
            onPressed: _saving ? null : _signOut,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: OnlineOnly(
        title: tr('Your shop needs internet'),
        message: tr(
          'Managing your shop, items and stock needs an internet connection. Connect to Wi-Fi or mobile data and try again.',
        ),
        child: AnimatedBuilder(
          animation: widget.store,
          builder: (context, _) {
            if (_loadingShop) {
              return const SkeletonDashboard(
                key: ValueKey('dashboard-loading'),
              );
            }
            final shop = widget.store.shopForOwner(widget.ownerEmail);
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                if (widget.store.isOwnerAuthAvailable &&
                    !widget.store.isEmailVerified) ...[
                  _VerificationBanner(
                    email: widget.ownerEmail,
                    sending: _sendingVerification,
                    checking: _checkingVerification,
                    onSend: _sendVerificationEmail,
                    onCheck: _checkVerification,
                  ),
                  const SizedBox(height: 14),
                ],
                if (widget.store.syncError case final error?) ...[
                  LoadErrorBanner(
                    message:
                        'A change was not saved online: ${_describeError(error)}',
                    onRetry: widget.store.clearSyncError,
                    actionLabel: tr('Dismiss'),
                  ),
                  const SizedBox(height: 14),
                ],
                if (_loadError != null) ...[
                  LoadErrorBanner(
                    message: 'Could not load your shop: $_loadError',
                    onRetry: _loadExistingShop,
                  ),
                  const SizedBox(height: 14),
                ],
                // Buyers' messages to this shop, with the live unread count.
                ListenableBuilder(
                  listenable: widget.store,
                  builder: (context, _) {
                    final shop = widget.store.shopForOwner(widget.ownerEmail);
                    if (shop == null) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: OutlinedButton.icon(
                        key: const ValueKey('open-customer-messages'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ChatInboxPage(
                              shopId: shop.id,
                              openItem: chatItemOpenerFor(widget.store),
                            ),
                          ),
                        ),
                        icon: ChatUnreadIcon(shopId: shop.id),
                        label: const AppText('Customer messages'),
                      ),
                    );
                  },
                ),
                const AppText(
                  'Shop profile',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 6),
                const AppText(
                  'Add your shop name, location, and details. Products you list will appear in the Shop tab.',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 16),
                _ShopPictureEditor(
                  store: widget.store,
                  ownerEmail: widget.ownerEmail,
                  pickPhotos: widget.pickPhotos,
                  describeError: _describeError,
                  ensureShop: _ensureShopSaved,
                ),
                const SizedBox(height: 16),
                _ShopLocationEditor(
                  store: widget.store,
                  ownerEmail: widget.ownerEmail,
                  describeError: _describeError,
                  ensureShop: _ensureShopSaved,
                  locate: widget.locate,
                ),
                const SizedBox(height: 16),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: InputDecoration(
                          labelText: tr('Shop name'),
                          helperText: tr('Required'),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) =>
                            _requiredField(value, 'Shop name'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _locationController,
                        textCapitalization: TextCapitalization.words,
                        decoration: InputDecoration(
                          labelText: tr('Location'),
                          helperText: tr('Required'),
                          hintText: tr('City, province'),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) => _requiredField(value, 'Location'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: tr('Shop information'),
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  key: _productsKey,
                  children: [
                    const Expanded(
                      child: AppText(
                        'Products',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: _saving ? null : _addProduct,
                      icon: const Icon(Icons.add, size: 18),
                      label: const AppText('Add Item'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (shop == null)
                  const AppText(
                    'Create your shop listing before adding products.',
                    style: TextStyle(color: AppColors.muted),
                  )
                else if (shop.products.isEmpty)
                  const AppText(
                    'No products listed yet.',
                    style: TextStyle(color: AppColors.muted),
                  )
                else
                  AnimatedSize(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: Column(
                      children: [
                        for (final (index, product) in sortedAz(
                          shop.products,
                          (product) => product.name,
                        ).indexed)
                          _OwnerProductTile(
                            key: ValueKey('owner-product-$index-${product.id}'),
                            product: product,
                            onEdit: () => _editProduct(product),
                            onDelete: () => _deleteProduct(product),
                          ),
                      ],
                    ),
                  ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _saving ? null : _confirmDone,
                    child: _saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const AppText('Done'),
                  ),
                ),
                if (shop != null) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      onPressed: _saving ? null : _deleteShop,
                      icon: const Icon(Icons.delete_outline),
                      label: const AppText('Delete shop'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.danger,
                        minimumSize: const Size.fromHeight(46),
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Small in-button progress indicator shared by the verification actions.
const _verificationSpinner = SizedBox(
  width: 16,
  height: 16,
  child: CircularProgressIndicator(strokeWidth: 2),
);

class _VerificationBanner extends StatelessWidget {
  const _VerificationBanner({
    required this.email,
    required this.sending,
    required this.checking,
    required this.onSend,
    required this.onCheck,
  });

  final String email;
  final bool sending;
  final bool checking;
  final VoidCallback onSend;
  final VoidCallback onCheck;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primaryBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.mark_email_unread_outlined,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppText(
                      'Verify your email',
                      style: TextStyle(
                        color: AppColors.ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'We sent a verification link to $email. Confirm it to secure your owner account.',
                      style: const TextStyle(
                        color: AppColors.inkSoft,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 2,
            children: [
              TextButton(
                onPressed: sending ? null : onSend,
                child: sending
                    ? _verificationSpinner
                    : const AppText('Resend email'),
              ),
              TextButton(
                onPressed: checking ? null : onCheck,
                child: checking
                    ? _verificationSpinner
                    : const AppText('I have verified'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OwnerProductTile extends StatelessWidget {
  const _OwnerProductTile({
    required this.product,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final ShopProduct product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: product.hasImage
          ? ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image(
                image: product.imageProvider,
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.broken_image_outlined,
                  color: AppColors.danger,
                ),
              ),
            )
          : Icon(
              product.isAvailable
                  ? Icons.inventory_2_outlined
                  : Icons.remove_shopping_cart_outlined,
              color: product.isAvailable ? AppColors.primary : AppColors.danger,
            ),
      title: Text(product.name),
      subtitle: Text(
        '${product.category} · '
        '${product.price > 0 ? formatPeso(product.price) : 'No price'} · '
        '${product.quantity} in stock · '
        '${product.isAvailable ? 'Available' : 'Unavailable'}',
      ),
      onTap: onEdit,
      trailing: PopupMenuButton<_ProductAction>(
        tooltip: tr('Product options'),
        onSelected: (action) {
          switch (action) {
            case _ProductAction.edit:
              onEdit();
            case _ProductAction.delete:
              onDelete();
          }
        },
        itemBuilder: (context) => const [
          PopupMenuItem(
            value: _ProductAction.edit,
            child: ListTile(
              leading: Icon(Icons.edit_outlined),
              title: AppText('Edit product'),
              contentPadding: EdgeInsets.zero,
            ),
          ),
          PopupMenuItem(
            value: _ProductAction.delete,
            child: ListTile(
              leading: Icon(Icons.delete_outline),
              title: AppText('Delete product'),
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }
}

enum _ProductAction { edit, delete }

class _ProductDetails {
  const _ProductDetails({
    required this.name,
    required this.category,
    required this.brand,
    required this.condition,
    required this.description,
    required this.price,
    required this.quantity,
    required this.imageUrl,
    required this.motorcycles,
    required this.fitsAll,
    required this.specs,
    this.newPhoto,
  });

  final String name;
  final String category;
  final String brand;
  final String condition;
  final String description;
  final double price;
  final int quantity;
  final String imageUrl;
  final List<String> motorcycles;
  final bool fitsAll;
  final List<FitSpec> specs;

  /// A replacement cover photo picked on the device; uploaded on save.
  final PickedPhoto? newPhoto;
}

class _EditProductSheet extends StatefulWidget {
  const _EditProductSheet({
    required this.product,
    this.specRows,
    this.pickPhotos,
    this.canUploadPhotos = false,
  });

  final ShopProduct product;
  final List<ItemSpecRow>? specRows;
  final ItemPhotoPicker? pickPhotos;

  /// Whether picked photos can be stored (Firebase Storage is set up).
  final bool canUploadPhotos;

  @override
  State<_EditProductSheet> createState() => _EditProductSheetState();
}

class _EditProductSheetState extends State<_EditProductSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.product.name);
  late final _brandController = TextEditingController(
    text: widget.product.brand,
  );
  late final _descriptionController = TextEditingController(
    text: widget.product.description,
  );
  late final _priceController = TextEditingController(
    text: widget.product.price > 0
        ? widget.product.price.toStringAsFixed(2)
        : '',
  );
  late final _quantityController = TextEditingController(
    text: widget.product.quantity.toString(),
  );
  late final _imageUrlController = TextEditingController(
    text: widget.product.imageUrl,
  );

  /// Replacement cover photo picked in this sheet, if any.
  PickedPhoto? _newPhoto;

  Future<void> _changePhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const AppText('Take a photo'),
              onTap: () => Navigator.of(context).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const AppText('Choose from gallery'),
              onTap: () => Navigator.of(context).pop(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;
    List<PickedPhoto> picked;
    try {
      picked = await (widget.pickPhotos ?? defaultItemPhotoPicker)(source, 1);
    } catch (_) {
      _toast(
        'Could not open your photos. You can paste an image link instead.',
      );
      return;
    }
    if (!mounted || picked.isEmpty) return;
    final photo = picked.first;
    if (!allowedItemPhotoTypes.contains(photo.extension) ||
        photo.bytes.length > maxPhotoBytes) {
      _toast('Use a JPG, PNG or WEBP photo, 10 MB or less.');
      return;
    }
    setState(() => _newPhoto = photo);
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _photoSection() {
    final newPhoto = _newPhoto;
    final product = widget.product;
    final placeholder = Container(
      color: AppColors.primarySoft,
      alignment: Alignment.center,
      child: const Icon(
        Icons.image_outlined,
        size: 40,
        color: AppColors.primary,
      ),
    );
    final Widget preview = newPhoto != null
        ? Image.memory(newPhoto.bytes, fit: BoxFit.cover)
        : product.hasImage
        ? Image(
            image: product.imageProvider,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => placeholder,
          )
        : placeholder;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            height: 170,
            child: KeyedSubtree(
              key: const ValueKey('edit-product-photo'),
              child: preview,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                key: const ValueKey('edit-product-change-photo'),
                onPressed: widget.canUploadPhotos ? _changePhoto : null,
                icon: const Icon(Icons.photo_camera_outlined, size: 18),
                label: Text(
                  product.hasImage || newPhoto != null
                      ? 'Change photo'
                      : 'Add photo',
                ),
              ),
            ),
            if (newPhoto != null) ...[
              const SizedBox(width: 8),
              TextButton(
                onPressed: () => setState(() => _newPhoto = null),
                child: const AppText('Undo'),
              ),
            ],
          ],
        ),
        if (newPhoto != null)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: AppText(
              'The new photo uploads when you save.',
              style: TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          )
        else if (!widget.canUploadPhotos)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: AppText(
              'Photo uploads are not set up yet. Paste a photo link below '
              'instead.',
              style: TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ),
      ],
    );
  }

  late String _category;
  late final List<String> _categories;
  late String? _condition = widget.product.condition.isEmpty
      ? null
      : widget.product.condition;
  List<ItemSpecRow> _rows = const [];
  late MotorcycleFit _fit;

  /// One editable value per motorcycle in the saved specs.
  late final Map<String, TextEditingController> _specValues = {
    for (final spec in widget.product.specs)
      spec.motorcycle: TextEditingController(text: spec.value),
  };

  @override
  void initState() {
    super.initState();
    _category = widget.product.category.trim().isEmpty
        ? shopProductCategories.first
        : widget.product.category;
    _categories = {
      ...shopProductCategories,
      if (_category.isNotEmpty) _category,
    }.toList(growable: false);
    _rows = widget.specRows ?? const [];
    _fit = _fitFor(_rows);
    if (widget.specRows == null) {
      loadItemSpecs().then((rows) {
        if (mounted) {
          setState(() {
            _rows = rows;
            _fit = _fitFor(rows);
          });
        }
      }, onError: (_) {});
    }
  }

  /// Saved motorcycles that are not in the table (from older listings).
  /// They have no checkbox, so they are kept as they are when saving.
  List<String> _unlisted = const [];

  /// Checks the saved motorcycles that are in the table.
  MotorcycleFit _fitFor(List<ItemSpecRow> rows) {
    final listed = {for (final row in rows) row.motorcycle};
    final saved = widget.product.motorcycles;
    _unlisted = saved.where((m) => !listed.contains(m)).toList();
    return MotorcycleFit(
      models: saved.where(listed.contains).toSet(),
      universal: widget.product.fitsAll,
    );
  }

  @override
  void dispose() {
    for (final controller in [
      _nameController,
      _brandController,
      _descriptionController,
      _priceController,
      _quantityController,
      _imageUrlController,
      ..._specValues.values,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_fit.isValid && _unlisted.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: AppText(
            'Please check at least 1 motorcycle, or choose Universal.',
          ),
        ),
      );
      return;
    }
    Navigator.of(context).pop(
      _ProductDetails(
        name: _nameController.text.trim(),
        category: _category,
        brand: _brandController.text.trim(),
        condition: _condition ?? '',
        description: _descriptionController.text.trim(),
        price: double.parse(_priceController.text.trim()),
        quantity: int.parse(_quantityController.text.trim()),
        imageUrl: _imageUrlController.text.trim(),
        newPhoto: _newPhoto,
        motorcycles: _fit.universal ? const [] : [..._fit.models, ..._unlisted],
        fitsAll: _fit.universal,
        specs: [
          for (final entry in _specValues.entries)
            if (!_fit.universal && _fit.models.contains(entry.key))
              FitSpec(motorcycle: entry.key, value: entry.value.text.trim()),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.product.specLabel;
    final product = widget.product;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Edit ${product.name}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              if (product.part.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  [
                    '${product.category} › ${product.part}',
                    if (product.isCustomPart) 'Custom',
                  ].join(' · '),
                  style: const TextStyle(color: AppColors.muted),
                ),
              ],
              const SizedBox(height: 16),
              _photoSection(),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: tr('Product name'),
                  border: OutlineInputBorder(),
                ),
                validator: (value) => _requiredField(value, 'Product name'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: InputDecoration(
                  labelText: tr('Category'),
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final category in _categories)
                    DropdownMenuItem(value: category, child: Text(category)),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _brandController,
                decoration: InputDecoration(
                  labelText: tr('Brand'),
                  hintText: 'e.g. NGK, Yamaha, Koso',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              SegmentedButton<String>(
                emptySelectionAllowed: true,
                showSelectedIcon: false,
                segments: [
                  for (final condition in productConditions)
                    ButtonSegment(value: condition, label: Text(condition)),
                ],
                selected: {?_condition},
                onSelectionChanged: (selected) => setState(
                  () => _condition = selected.isEmpty ? null : selected.first,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: NumberInput.price,
                      decoration: InputDecoration(
                        labelText: tr('Price (PHP)'),
                        prefixText: '₱ ',
                        errorMaxLines: 2,
                        border: OutlineInputBorder(),
                      ),
                      validator: NumberInput.priceError,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _quantityController,
                      keyboardType: TextInputType.number,
                      inputFormatters: NumberInput.wholeNumber,
                      decoration: InputDecoration(
                        labelText: tr('Quantity'),
                        errorMaxLines: 2,
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (_) => setState(() {}),
                      // 0 is allowed here: it lists the item as Out of stock.
                      validator: (value) =>
                          NumberInput.wholeNumberError(value, min: 0),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                (int.tryParse(_quantityController.text.trim()) ?? 1) > 0
                    ? 'This item will be listed as available in your shop.'
                    : 'Quantity 0 shows this item as Out of stock.',
                style: const TextStyle(color: AppColors.muted, fontSize: 12),
              ),
              const SizedBox(height: 16),
              const AppText(
                'Which motorcycles does this fit?',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              MotorcycleChecklist(
                byBrand: motorcyclesByBrand(_rows),
                value: _fit,
                onChanged: (fit) => setState(() => _fit = fit),
              ),
              if (label.isNotEmpty && !_fit.universal)
                for (final row in _rows)
                  if (_fit.models.contains(row.motorcycle)) ...[
                    const SizedBox(height: 10),
                    TextFormField(
                      key: ValueKey('edit-spec-${row.motorcycle}'),
                      controller: _specValues.putIfAbsent(
                        row.motorcycle,
                        TextEditingController.new,
                      ),
                      decoration: InputDecoration(
                        labelText:
                            '${motorcycleModel(row.motorcycle)} – $label',
                        hintText: tr('Not available, please type it in'),
                        floatingLabelBehavior: FloatingLabelBehavior.always,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ],
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                maxLength: 1000,
                decoration: InputDecoration(
                  labelText: tr('Description or information'),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 4),
              TextFormField(
                controller: _imageUrlController,
                keyboardType: TextInputType.url,
                autocorrect: false,
                decoration: InputDecoration(
                  labelText: tr('Cover photo URL'),
                  hintText: 'https://example.com/photo.jpg',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  // Older listings without a photo may stay that way here.
                  if (trimmed.isEmpty) return null;
                  final uri = Uri.tryParse(trimmed);
                  if (uri == null ||
                      uri.host.isEmpty ||
                      (uri.scheme != 'http' && uri.scheme != 'https')) {
                    return 'Enter a valid https image URL.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _submit,
                child: const AppText('Save product details'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Shop picture": the banner shown on the shop list and the shop page. It is
/// uploaded and saved straight away, separately from the shop details form.
class _ShopPictureEditor extends StatefulWidget {
  const _ShopPictureEditor({
    required this.store,
    required this.ownerEmail,
    required this.describeError,
    required this.ensureShop,
    this.pickPhotos,
  });

  final ShopStore store;
  final String ownerEmail;
  final ItemPhotoPicker? pickPhotos;
  final String Function(Object error) describeError;

  /// Saves the shop details first when the shop is new. False when the
  /// details are not filled in yet.
  final Future<bool> Function() ensureShop;

  @override
  State<_ShopPictureEditor> createState() => _ShopPictureEditorState();
}

class _ShopPictureEditorState extends State<_ShopPictureEditor> {
  bool _busy = false;

  static const _placeholderColor = Color(0xFFE6E4E0);

  Future<void> _change() async {
    if (!await widget.ensureShop() || !mounted) return;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const ValueKey('shop-picture-camera'),
              leading: const Icon(Icons.photo_camera_outlined),
              title: const AppText('Take a photo'),
              onTap: () => Navigator.of(context).pop(ImageSource.camera),
            ),
            ListTile(
              key: const ValueKey('shop-picture-gallery'),
              leading: const Icon(Icons.photo_library_outlined),
              title: const AppText('Choose from gallery'),
              onTap: () => Navigator.of(context).pop(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;
    final List<PickedPhoto> picked;
    try {
      picked = await (widget.pickPhotos ?? defaultItemPhotoPicker)(source, 1);
    } catch (error) {
      _showError(error);
      return;
    }
    if (picked.isEmpty) return;
    final photo = picked.first;
    if (!allowedItemPhotoTypes.contains(photo.extension)) {
      _showError(StateError('Use a JPG, PNG or WEBP picture.'));
      return;
    }
    await _save(photo);
  }

  Future<void> _save(PickedPhoto? photo) async {
    setState(() => _busy = true);
    try {
      await widget.store.setShopBanner(
        ownerEmail: widget.ownerEmail,
        photo: photo,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              photo == null ? 'Shop picture removed.' : 'Shop picture saved.',
            ),
          ),
        );
      }
    } catch (error) {
      _showError(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showError(Object error) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Could not save the shop picture: ${widget.describeError(error)}',
        ),
        backgroundColor: AppColors.danger,
      ),
    );
  }

  Widget _preview(Shop? shop) {
    if (shop == null || !shop.hasBanner) {
      return const ColoredBox(
        color: _placeholderColor,
        child: Icon(
          Icons.storefront_outlined,
          size: 40,
          color: Color(0xFFB4B0AA),
        ),
      );
    }
    return Image.network(
      shop.bannerUrl.trim(),
      key: const ValueKey('shop-picture-preview'),
      fit: BoxFit.cover,
      frameBuilder: (context, child, frame, sync) => sync || frame != null
          ? child
          : const ColoredBox(color: _placeholderColor),
      errorBuilder: (context, error, stack) => const ColoredBox(
        color: _placeholderColor,
        child: Icon(Icons.broken_image_outlined),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final shop = widget.store.shopForOwner(widget.ownerEmail);
        final Widget actions;
        final hasPicture = shop?.hasBanner ?? false;
        if (!widget.store.canUploadPhotos) {
          actions = const AppText(
            'Picture uploads need the online shop.',
            style: TextStyle(color: AppColors.muted, fontSize: 12),
          );
        } else {
          actions = Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  key: const ValueKey('shop-picture-change'),
                  onPressed: _busy ? null : _change,
                  icon: _busy
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.add_photo_alternate_outlined),
                  label: AppText(hasPicture ? 'Change picture' : 'Add picture'),
                ),
              ),
            ],
          );
        }
        return Container(
          key: const ValueKey('shop-picture-editor'),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _RequiredTitle('Shop picture', fontSize: 15),
              const SizedBox(height: 4),
              const AppText(
                'Required. Shown on the shop list and at the top of your shop '
                'page.',
                style: TextStyle(color: AppColors.muted, fontSize: 12),
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(aspectRatio: 16 / 9, child: _preview(shop)),
              ),
              const SizedBox(height: 10),
              actions,
            ],
          ),
        );
      },
    );
  }
}

/// "Shop location": the shop's exact pin, so buyers can see where it is.
/// Saved straight away, separately from the shop details form. Only the
/// shop's location is stored.
class _ShopLocationEditor extends StatefulWidget {
  const _ShopLocationEditor({
    required this.store,
    required this.ownerEmail,
    required this.describeError,
    required this.ensureShop,
    this.locate,
  });

  final ShopStore store;
  final String ownerEmail;
  final String Function(Object error) describeError;
  final Future<LatLng> Function()? locate;

  /// Saves the shop details first when the shop is new. False when the
  /// details are not filled in yet.
  final Future<bool> Function() ensureShop;

  @override
  State<_ShopLocationEditor> createState() => _ShopLocationEditorState();
}

class _ShopLocationEditorState extends State<_ShopLocationEditor> {
  bool _busy = false;

  Future<void> _pick() async {
    if (!await widget.ensureShop() || !mounted) return;
    final shop = widget.store.shopForOwner(widget.ownerEmail);
    if (shop == null) return;
    final picked = await Navigator.of(context).push<LatLng>(
      MaterialPageRoute(
        builder: (_) => ShopLocationPicker(
          initial: shop.hasLocation
              ? LatLng(shop.latitude!, shop.longitude!)
              : null,
          locate: widget.locate,
        ),
      ),
    );
    if (picked == null || !mounted) return;
    await _save(picked);
  }

  Future<void> _save(LatLng? point) async {
    setState(() => _busy = true);
    try {
      await widget.store.setShopLocation(
        ownerEmail: widget.ownerEmail,
        latitude: point?.latitude,
        longitude: point?.longitude,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText(
              point == null ? 'Shop location removed.' : 'Shop location saved.',
            ),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${tr('Could not save the shop location:')} '
              '${widget.describeError(error)}',
            ),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final shop = widget.store.shopForOwner(widget.ownerEmail);
        return Container(
          key: const ValueKey('shop-location-editor'),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _RequiredTitle('Shop location', fontSize: 16),
              const SizedBox(height: 4),
              const AppText(
                'Required. Pin your shop on the map so buyers can see exactly '
                'where it is.',
                style: TextStyle(color: AppColors.muted, fontSize: 13),
              ),
              const SizedBox(height: 10),
              ...[
                if (shop != null && shop.hasLocation) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      height: 140,
                      child: ShopPinMap(
                        key: const ValueKey('shop-location-preview'),
                        point: LatLng(shop.latitude!, shop.longitude!),
                        interactive: false,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.tonalIcon(
                        key: const ValueKey('set-shop-location'),
                        onPressed: _busy ? null : _pick,
                        icon: _busy
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.location_on_outlined, size: 18),
                        label: AppText(
                          shop?.hasLocation ?? false
                              ? 'Change location'
                              : 'Set shop location',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// A section title marked as required with a red star.
class _RequiredTitle extends StatelessWidget {
  const _RequiredTitle(this.text, {required this.fontSize});

  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: tr(text),
        children: const [
          TextSpan(
            text: ' *',
            style: TextStyle(color: AppColors.danger),
          ),
        ],
      ),
      style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w900),
    );
  }
}
