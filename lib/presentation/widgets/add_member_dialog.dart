import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/family_member.dart';
import '../../core/constants/colors.dart';

class AddMemberDialog extends StatefulWidget {
  final FamilyMember? parent; // If adding a child
  final FamilyMember? spouseTo; // If adding a spouse
  final FamilyMember? memberToEdit; // If editing
  final bool isRoot;
  final VoidCallback? onDelete;

  const AddMemberDialog({
    super.key,
    this.parent,
    this.spouseTo,
    this.memberToEdit,
    this.isRoot = false,
    this.onDelete,
  });

  @override
  State<AddMemberDialog> createState() => _AddMemberDialogState();
}

class _AddMemberDialogState extends State<AddMemberDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _relationController;
  late TextEditingController _mobileController;
  String _gender = 'Male';
  
  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.memberToEdit?.name ?? '');
    _relationController = TextEditingController(text: widget.memberToEdit?.relation ?? '');
    _mobileController = TextEditingController(text: widget.memberToEdit?.mobile ?? '');
    _gender = widget.memberToEdit?.gender ?? 'Male';
    
    if (widget.spouseTo != null) {
      _relationController.text = _gender == 'Male' ? 'Husband' : 'Wife';
    } else if (widget.parent != null) {
      _relationController.text = _gender == 'Male' ? 'Son' : 'Daughter';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _relationController.dispose();
    _mobileController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String title = widget.memberToEdit != null 
        ? 'Edit Member' 
        : widget.spouseTo != null 
            ? 'Add Spouse' 
            : widget.parent != null 
                ? 'Add Child' 
                : 'Add Root Member';

    return AlertDialog(
      title: Text(title, style: const TextStyle(color: AppColors.primary)),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) => value!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _gender,
                decoration: const InputDecoration(labelText: 'Gender'),
                items: ['Male', 'Female'].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                onChanged: (val) {
                  setState(() {
                    _gender = val!;
                    // Auto-update relation suggestion
                    if (widget.spouseTo != null) {
                      _relationController.text = _gender == 'Male' ? 'Husband' : 'Wife';
                    } else if (widget.parent != null) {
                      _relationController.text = _gender == 'Male' ? 'Son' : 'Daughter';
                    }
                  });
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _relationController,
                decoration: const InputDecoration(labelText: 'Relation'),
                validator: (value) => value!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _mobileController,
                decoration: const InputDecoration(labelText: 'Mobile'),
                keyboardType: TextInputType.phone,
              ),
            ],
          ),
        ),
      ),
      actions: [
        if (widget.memberToEdit != null && widget.onDelete != null)
          TextButton(
            onPressed: widget.onDelete,
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final newMember = FamilyMember(
                id: widget.memberToEdit?.id ?? const Uuid().v4(),
                name: _nameController.text,
                gender: _gender,
                relation: _relationController.text,
                mobile: _mobileController.text,
                profilePicture: widget.memberToEdit?.profilePicture ?? 'test',
                spouse: widget.memberToEdit?.spouse, // Preserve existing spouse if editing
                children: widget.memberToEdit?.children ?? [], // Preserve children if editing
              );
              Navigator.pop(context, newMember);
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
