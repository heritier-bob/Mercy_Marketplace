import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../../config/ps_colors.dart';
import '../../../../../../core/vendor/api/common/ps_status.dart';
import '../../../../../../core/vendor/constant/ps_constants.dart';
import '../../../../../../core/vendor/constant/ps_dimens.dart';
import '../../../../../../core/vendor/provider/entry/item_entry_provider.dart';
import '../../../../../../core/vendor/provider/language/app_localization_provider.dart';
import '../../../../../../core/vendor/provider/product/item_entry_provider.dart';
import '../../../../../../core/vendor/provider/user/user_provider.dart';
import '../../../../../../core/vendor/repository/item_entry_field_repository.dart';
import '../../../../../../core/vendor/repository/product_repository.dart';
import '../../../../../../core/vendor/utils/ps_progress_dialog.dart';
import '../../../../../../core/vendor/utils/utils.dart';
import '../../../../../../core/vendor/viewobject/common/ps_value_holder.dart';
import '../../../../../../core/vendor/viewobject/holder/item_entry_parameter_holder.dart';
import '../../../../../../core/vendor/viewobject/holder/request_path_holder.dart';
import '../../../../../../core/vendor/viewobject/product.dart';
import '../../../../../../core/vendor/viewobject/entry_product_relation.dart';
import '../../../common/ps_button_widget.dart';

class CsvImportView extends StatefulWidget {
  @override
  _CsvImportViewState createState() => _CsvImportViewState();
}

class _CsvImportViewState extends State<CsvImportView> {
  String? _filePath;
  List<List<dynamic>>? _csvData;
  bool _isImporting = false;
  int _successCount = 0;
  int _failCount = 0;
  String _statusMessage = '';

  // Constantes pour les champs personnalisés (Custom Fields)
  static const String _kKeyOrganisation = 'ps-itm00002';
  // static const String _kKeyStartDate = 'ps-itm00003'; // Réservé pour usage futur
  // static const String _kKeyEndDate = 'ps-itm00004';   // Réservé pour usage futur

  Future<void> _pickFile() async {
    final FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: <String>['csv'],
    );

    if (result != null) {
      final File file = File(result.files.single.path!);
      final String input = await file.readAsString(encoding: utf8);
      final List<List<dynamic>> rows = const CsvToListConverter().convert(input);

      setState(() {
        _filePath = result.files.single.name;
        _csvData = rows;
        _statusMessage = 'Fichier chargé : ${rows.length - 1} offres détectées.';
      });
    }
  }

  Future<void> _startImport(ItemEntryProvider provider, PsValueHolder valueHolder, AppLocalization langProvider, UserProvider userProvider) async {
    if (_csvData == null || _csvData!.isEmpty) return;
    
    // MODIFICATION : Vérification finale du rôle avant l'import
    final bool canPostJob = userProvider.hasData && 
        (userProvider.user.data!.roleId == PsConst.ONE || 
         userProvider.user.data!.roleId == '4' || 
         userProvider.user.data!.roleId == '5');

    if (!canPostJob) {
      setState(() {
        _statusMessage = 'Erreur : Vous n\'avez pas l\'autorisation de poster des offres.';
      });
      return;
    }

    setState(() {
      _isImporting = true;
      _successCount = 0;
      _failCount = 0;
      _statusMessage = 'Importation en cours...';
    });

    for (int i = 1; i < _csvData!.length; i++) {
      final List<dynamic> row = _csvData![i];
      // On s'attend à au moins 10 colonnes maintenant
      if (row.length < 5) {
        _failCount++;
        continue;
      }

      try {
        final String title = row[0].toString();
        final String description = row[1].toString();
        final String price = row[2].toString();
        final String subCatId = row[3].toString();
        final String cityId = row[4].toString();
        final String townshipId = row.length > 5 ? row[5].toString() : '';
        final String organisation = row.length > 6 ? row[6].toString() : '';
        final String phone = row.length > 7 ? row[7].toString() : '';
        final String address = row.length > 8 ? row[8].toString() : '';
        
        // Construction des relations (Custom Fields)
        final List<EntryProductRelation> relations = <EntryProductRelation>[];
        if (organisation.isNotEmpty) {
          relations.add(EntryProductRelation(coreKeyId: _kKeyOrganisation, value: organisation));
        }
        if (address.isNotEmpty) {
          relations.add(EntryProductRelation(coreKeyId: 'ps-itm00009', value: address));
        }

        final ItemEntryParameterHolder holder = ItemEntryParameterHolder(
          vendorId: '',
          title: title,
          description: description,
          catId: '30', 
          subCatId: subCatId,
          itemLocationId: cityId,
          itemLocationTownshipId: townshipId,
          percent: '0',
          latitude: '0.0',
          longitude: '0.0',
          itemCurrencyId: valueHolder.defaultCurrencyId,
          isSoldOut: '0',
          originalPrice: price,
          addedUserId: valueHolder.loginUserId,
          id: '',
          productRelation: relations,
          phoneNumList: phone,
        );

        final dynamic result = await provider.postItemEntry(
          holder.toMap(),
          valueHolder.loginUserId!,
          langProvider.currentLocale.languageCode,
        );

        if (result.status == PsStatus.SUCCESS) {
          _successCount++;
        } else {
          _failCount++;
        }
      } catch (e) {
        _failCount++;
      }

      setState(() {
        _statusMessage = 'Traitement : $i / ${_csvData!.length - 1}';
      });
    }

    setState(() {
      _isImporting = false;
      _statusMessage = 'Importation terminée !\nSuccès : $_successCount, Échecs : $_failCount';
    });
  }

  @override
  Widget build(BuildContext context) {
    final ItemEntryProvider itemEntryProvider = Provider.of<ItemEntryProvider>(context);
    final UserProvider userProvider = Provider.of<UserProvider>(context);
    final PsValueHolder valueHolder = Provider.of<PsValueHolder>(context);
    final AppLocalization langProvider = Provider.of<AppLocalization>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Importation CSV (Jobs)'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(PsDimens.space16),
        child: Column(
          children: <Widget>[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(PsDimens.space12),
              decoration: BoxDecoration(
                color: PsColors.info50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: PsColors.info200),
              ),
              child: const Text(
                'Ordre des colonnes CSV :\n1. Titre*\n2. Description*\n3. Prix*\n4. Sous-Catégorie ID\n5. Ville ID*\n6. Commune ID\n7. Organisation*\n8. Téléphone\n9. Adresse',
                style: TextStyle(fontSize: 13, height: 1.5),
              ),
            ),
            const SizedBox(height: PsDimens.space20),
            if (_filePath != null)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.insert_drive_file, color: Colors.green),
                  title: Text(_filePath!),
                  subtitle: Text('${_csvData?.length ?? 1 - 1} lignes prêtes'),
                ),
              ),
            const SizedBox(height: PsDimens.space10),
            PSButtonWidget(
              titleText: '1. Choisir le fichier CSV',
              onPressed: _isImporting ? null : _pickFile,
            ),
            const SizedBox(height: PsDimens.space16),
            if (_csvData != null && !_isImporting)
              PSButtonWidget(
                titleText: '2. Lancer l\'importation',
                colorData: Colors.green,
                onPressed: () => _startImport(itemEntryProvider, valueHolder, langProvider, userProvider),
              ),
            if (_isImporting)
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: CircularProgressIndicator(),
              ),
            const SizedBox(height: PsDimens.space20),
            if (_statusMessage.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: PsColors.achromatic100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _statusMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _failCount > 0 ? PsColors.error500 : PsColors.success500,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
