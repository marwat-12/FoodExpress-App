import 'package:flutter/material.dart';
import 'services/app_service.dart';

class MyAddressesScreen extends StatefulWidget {
  const MyAddressesScreen({super.key});

  @override
  State<MyAddressesScreen> createState() =>
      _MyAddressesScreenState();
}

class _MyAddressesScreenState extends State<MyAddressesScreen> {
  void _showAddAddressDialog({int? editIndex}) {
    final labelController = TextEditingController(
      text: editIndex != null
          ? globalAddresses[editIndex]['label']
          : '',
    );

    final addressController = TextEditingController(
      text: editIndex != null
          ? globalAddresses[editIndex]['address']
          : '',
    );

    String selectedType = editIndex != null
        ? globalAddresses[editIndex]['type']
        : 'Home';

    final List<String> types = ['Home', 'Office', 'Other'];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [

                    Text(
                      editIndex != null
                          ? 'Edit Address'
                          : 'Add New Address',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Address Type Buttons
                    Row(
                      children: types.map((type) {
                        bool isSelected =
                            selectedType == type;

                        return Padding(
                          padding:
                          const EdgeInsets.only(
                              right: 8),
                          child: GestureDetector(
                            onTap: () {
                              setDialogState(() {
                                selectedType = type;
                              });
                            },
                            child: Container(
                              padding:
                              const EdgeInsets
                                  .symmetric(
                                  horizontal: 14,
                                  vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Colors.orange
                                    : Colors.grey[100],
                                borderRadius:
                                BorderRadius
                                    .circular(10),
                              ),
                              child: Text(
                                type,
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.black87,
                                  fontWeight:
                                  FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 16),

                    // Label Field
                    TextField(
                      controller: labelController,
                      decoration: InputDecoration(
                        labelText:
                        'Label (e.g. My Home)',
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(
                          borderRadius:
                          BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Address Field
                    TextField(
                      controller: addressController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: 'Full Address',
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(
                          borderRadius:
                          BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          if (labelController.text
                              .trim()
                              .isEmpty ||
                              addressController.text
                                  .trim()
                                  .isEmpty) {

                            ScaffoldMessenger.of(context)
                                .showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'Please fill all fields'),
                                backgroundColor:
                                Colors.red,
                              ),
                            );

                            return;
                          }

                          setState(() {

                            if (editIndex != null) {

                              // Update Address
                              globalAddresses[
                              editIndex] = {

                                'label':
                                labelController.text
                                    .trim(),

                                'address':
                                addressController.text
                                    .trim(),

                                'type': selectedType,

                                'isDefault':
                                globalAddresses[
                                editIndex]
                                ['isDefault'],
                              };

                            } else {

                              // Add Address
                              globalAddresses.add({

                                'label':
                                labelController.text
                                    .trim(),

                                'address':
                                addressController.text
                                    .trim(),

                                'type': selectedType,

                                'isDefault':
                                globalAddresses
                                    .isEmpty,
                              });
                            }
                          });

                          Navigator.pop(context);

                          ScaffoldMessenger.of(context)
                              .showSnackBar(
                            SnackBar(
                              content: Text(
                                editIndex != null
                                    ? 'Address updated!'
                                    : 'Address added!',
                              ),
                              backgroundColor:
                              Colors.green,
                            ),
                          );
                        },

                        style:
                        ElevatedButton.styleFrom(
                          backgroundColor:
                          Colors.orange,
                          padding:
                          const EdgeInsets.symmetric(
                              vertical: 14),
                          shape:
                          RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(
                                12),
                          ),
                        ),

                        child: Text(
                          editIndex != null
                              ? 'Update Address'
                              : 'Add Address',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _deleteAddress(int index) {

    setState(() {

      globalAddresses.removeAt(index);

      if (globalAddresses.isNotEmpty) {

        globalAddresses[0]['isDefault'] = true;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Address deleted'),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _setDefault(int index) {

    setState(() {

      for (int i = 0;
      i < globalAddresses.length;
      i++) {

        globalAddresses[i]['isDefault'] =
            i == index;
      }
    });
  }

  IconData _typeIcon(String type) {

    switch (type) {

      case 'Home':
        return Icons.home_outlined;

      case 'Office':
        return Icons.business_outlined;

      default:
        return Icons.location_on_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: Colors.grey[100],

      appBar: AppBar(

        backgroundColor: Colors.white,

        elevation: 0,

        leading: GestureDetector(

          onTap: () => Navigator.pop(context),

          child: const Icon(
            Icons.arrow_back,
            color: Colors.black87,
          ),
        ),

        title: const Text(

          'My Addresses',

          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),

        actions: [

          IconButton(

            onPressed: () =>
                _showAddAddressDialog(),

            icon: const Icon(
              Icons.add,
              color: Colors.orange,
              size: 28,
            ),
          ),
        ],
      ),

      body: globalAddresses.isEmpty

          ? Center(

        child: Column(

          mainAxisAlignment:
          MainAxisAlignment.center,

          children: [

            const Icon(
              Icons.location_off_outlined,
              size: 80,
              color: Colors.grey,
            ),

            const SizedBox(height: 16),

            const Text(

              'No Addresses Yet',

              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),

            const SizedBox(height: 8),

            const Text(

              'Add your delivery addresses',

              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 24),

            ElevatedButton(

              onPressed: () =>
                  _showAddAddressDialog(),

              style:
              ElevatedButton.styleFrom(

                backgroundColor:
                Colors.orange,

                shape:
                RoundedRectangleBorder(

                  borderRadius:
                  BorderRadius.circular(12),
                ),

                padding:
                const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12),
              ),

              child: const Text(

                'Add Address',

                style: TextStyle(
                    color: Colors.white),
              ),
            ),
          ],
        ),
      )

          : ListView.builder(

        padding: const EdgeInsets.all(16),

        itemCount: globalAddresses.length,

        itemBuilder: (context, index) {

          final addr =
          globalAddresses[index];

          return Container(

            margin:
            const EdgeInsets.only(
                bottom: 12),

            padding:
            const EdgeInsets.all(16),

            decoration: BoxDecoration(

              color: Colors.white,

              borderRadius:
              BorderRadius.circular(16),

              border: addr['isDefault']

                  ? Border.all(
                  color: Colors.orange,
                  width: 1.5)

                  : null,
            ),

            child: Column(

              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [

                Row(

                  children: [

                    Container(

                      width: 42,
                      height: 42,

                      decoration: BoxDecoration(

                        color: Colors.orange
                            .withValues(alpha: 0.1),

                        borderRadius:
                        BorderRadius.circular(
                            10),
                      ),

                      child: Icon(

                        _typeIcon(
                            addr['type']),

                        color: Colors.orange,

                        size: 22,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(

                      child: Column(

                        crossAxisAlignment:
                        CrossAxisAlignment
                            .start,

                        children: [

                          Row(

                            children: [

                              Text(

                                addr['label'],

                                style:
                                const TextStyle(

                                  fontWeight:
                                  FontWeight.bold,

                                  fontSize: 15,

                                  color:
                                  Colors.black87,
                                ),
                              ),

                              if (addr[
                              'isDefault']) ...[

                                const SizedBox(
                                    width: 8),

                                Container(

                                  padding:
                                  const EdgeInsets
                                      .symmetric(
                                      horizontal:
                                      8,
                                      vertical:
                                      2),

                                  decoration:
                                  BoxDecoration(

                                    color:
                                    Colors.orange,

                                    borderRadius:
                                    BorderRadius
                                        .circular(
                                        6),
                                  ),

                                  child:
                                  const Text(

                                    'Default',

                                    style:
                                    TextStyle(

                                      color:
                                      Colors.white,

                                      fontSize:
                                      10,

                                      fontWeight:
                                      FontWeight
                                          .bold,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),

                          const SizedBox(
                              height: 4),

                          Text(

                            addr['address'],

                            style:
                            const TextStyle(

                              color: Colors.grey,

                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                const Divider(height: 1),

                const SizedBox(height: 12),

                Row(

                  children: [

                    if (!addr['isDefault'])

                      GestureDetector(

                        onTap: () =>
                            _setDefault(index),

                        child: const Text(

                          'Set as Default',

                          style: TextStyle(
                            color: Colors.orange,
                            fontSize: 13,
                            fontWeight:
                            FontWeight.w600,
                          ),
                        ),
                      ),

                    const Spacer(),

                    // Edit
                    GestureDetector(

                      onTap: () =>
                          _showAddAddressDialog(
                              editIndex: index),

                      child: Row(

                        children: const [

                          Icon(
                            Icons.edit_outlined,
                            color: Colors.blue,
                            size: 16,
                          ),

                          SizedBox(width: 4),

                          Text(

                            'Edit',

                            style: TextStyle(
                              color: Colors.blue,
                              fontSize: 13,
                              fontWeight:
                              FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 16),

                    // Delete
                    GestureDetector(

                      onTap: () =>
                          _deleteAddress(index),

                      child: Row(

                        children: const [

                          Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                            size: 16,
                          ),

                          SizedBox(width: 4),

                          Text(

                            'Delete',

                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 13,
                              fontWeight:
                              FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),

      floatingActionButton:
      globalAddresses.isEmpty

          ? null

          : FloatingActionButton(

        onPressed: () =>
            _showAddAddressDialog(),

        backgroundColor: Colors.orange,

        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),
    );
  }
}