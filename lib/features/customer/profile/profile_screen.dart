// UI screen for the profile feature.
import 'package:app/app/routes.dart';
import 'package:app/core/constants/app_constants.dart';
import 'package:app/core/utils/validators.dart';
import 'package:app/core/widgets/app_button.dart';
import 'package:app/core/widgets/loading_overlay.dart';
import 'package:app/models/user_model.dart';
import 'package:app/services/auth_service.dart';
import 'package:app/services/storage_service.dart';
import 'package:app/services/user_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoading = false;

  Future<void> _handlePickAvatar(String uid) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );
    if (image == null) return;

    final Uint8List bytes = await image.readAsBytes();

    setState(() => _isLoading = true);
    try {
      final photoUrl = await StorageService.instance.uploadAvatar(
        bytes: bytes,
        uid: uid,
      );
      await UserService.instance.updateProfile(uid: uid, photoUrl: photoUrl);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to update avatar: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showEditProfileDialog(UserModel profile) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: profile.name);
    final phoneController = TextEditingController(text: profile.phone);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Edit Profile"),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: "Full Name"),
                  validator: Validators.name,
                ),
                const SizedBox(height: AppConstants.spacing12),
                TextFormField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: "Phone Number"),
                  validator: Validators.phone,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                Navigator.pop(context);

                final messenger = ScaffoldMessenger.of(this.context);
                setState(() => _isLoading = true);
                try {
                  await UserService.instance.updateProfile(
                    uid: profile.uid,
                    name: nameController.text.trim(),
                    phone: phoneController.text.trim(),
                  );
                } catch (e) {
                  if (mounted) {
                    messenger.showSnackBar(
                      SnackBar(content: Text("Failed to update profile: $e")),
                    );
                  }
                } finally {
                  if (mounted) setState(() => _isLoading = false);
                }
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = AuthService.instance.currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("My Profile")),
        body: Center(
          child: SizedBox(
            width: 200,
            child: AppButton(
              label: "Log In",
              onPressed: () =>
                  Navigator.pushReplacementNamed(context, AppRoutes.login),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Profile"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          StreamBuilder<UserModel?>(
            stream: UserService.instance.streamUser(user.uid),
            builder: (context, snapshot) {
              if (!snapshot.hasData || snapshot.data == null)
                return const SizedBox();
              return IconButton(
                icon: const Icon(Icons.edit_rounded),
                onPressed: () => _showEditProfileDialog(snapshot.data!),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          StreamBuilder<UserModel?>(
            stream: UserService.instance.streamUser(user.uid),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const LoadingIndicator();
              }
              if (snapshot.hasError ||
                  !snapshot.hasData ||
                  snapshot.data == null) {
                return const Center(
                  child: Text("Error loading profile details."),
                );
              }

              final profile = snapshot.data!;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(AppConstants.spacing24),
                child: Column(
                  children: [

                    GestureDetector(
                      onTap: () => _handlePickAvatar(profile.uid),
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          CircleAvatar(
                            radius: 50,
                            backgroundColor: theme.colorScheme.primary
                                .withValues(alpha: 0.1),
                            backgroundImage: profile.photoUrl.isNotEmpty
                                ? NetworkImage(profile.photoUrl)
                                : null,
                            child: profile.photoUrl.isEmpty
                                ? Text(
                                    profile.name.isNotEmpty
                                        ? profile.name[0].toUpperCase()
                                        : 'U',
                                    style: TextStyle(
                                      fontSize: 36,
                                      fontWeight: FontWeight.bold,
                                      color: theme.colorScheme.primary,
                                    ),
                                  )
                                : null,
                          ),

                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              color: Colors.white,
                              size: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacing16),

                    Text(
                      profile.name,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontSize: 22,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      profile.email,
                      style: TextStyle(color: Colors.grey.shade500),
                    ),
                    const SizedBox(height: 12),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        profile.role.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacing32),

                    Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusLarge,
                        ),
                        side: BorderSide(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(
                              Icons.receipt_long_rounded,
                              color: Colors.blue,
                            ),
                            title: const Text("My Orders"),
                            trailing: const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 16,
                            ),
                            onTap: () =>
                                Navigator.pushNamed(context, AppRoutes.orders),
                          ),
                          const Divider(height: 1, indent: 56),
                          ListTile(
                            leading: const Icon(
                              Icons.favorite_rounded,
                              color: Colors.red,
                            ),
                            title: const Text("My Wishlist"),
                            trailing: const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 16,
                            ),
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRoutes.wishlist,
                            ),
                          ),
                          const Divider(height: 1, indent: 56),
                          ListTile(
                            leading: const Icon(
                              Icons.location_on_rounded,
                              color: Colors.orange,
                            ),
                            title: const Text("Shipping Addresses"),
                            trailing: const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 16,
                            ),
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRoutes.addresses,
                            ),
                          ),
                          const Divider(height: 1, indent: 56),
                          ListTile(
                            leading: const Icon(
                              Icons.phone_iphone_rounded,
                              color: Colors.green,
                            ),
                            title: const Text("Phone Number"),
                            subtitle: Text(
                              profile.phone.isNotEmpty
                                  ? profile.phone
                                  : 'Not provided',
                            ),
                          ),
                          const Divider(height: 1, indent: 56),
                          ListTile(
                            leading: const Icon(
                              Icons.calendar_month_rounded,
                              color: Colors.grey,
                            ),
                            title: const Text("Member Since"),
                            subtitle: Text(
                              "${profile.createdAt.year}-${profile.createdAt.month.toString().padLeft(2, '0')}-${profile.createdAt.day.toString().padLeft(2, '0')}",
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacing32),

                    AppButton.outlined(
                      label: "Log Out",
                      color: Colors.red,
                      onPressed: () async {
                        await AuthService.instance.signOut();
                        if (context.mounted) {
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            AppRoutes.login,
                            (route) => false,
                          );
                        }
                      },
                    ),
                  ],
                ),
              );
            },
          ),
          if (_isLoading) const LoadingOverlay(message: "Updating Profile..."),
        ],
      ),
    );
  }
}
