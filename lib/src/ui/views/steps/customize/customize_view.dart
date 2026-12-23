import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import 'package:flutter_installer/src/app/models/user_choice.model.dart';
import 'package:flutter_installer/src/ui/global/app_colors.dart';
import 'package:flutter_installer/src/ui/global/ui_helpers.dart';
import 'package:flutter_installer/src/ui/widgets/custom_button.dart';
import 'package:flutter_installer/src/ui/widgets/expanded_container.dart';
import 'package:flutter_installer/src/ui/widgets/text_link.dart';

import './customize_view_model.dart';

class CustomizeView extends StatelessWidget {
  final UserChoice userChoice;
  final Function(UserChoice userChoice) onNextPressed;

  const CustomizeView({
    this.userChoice,
    @required this.onNextPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<CustomizeViewModel>.reactive(
      viewModelBuilder: () => CustomizeViewModel(),
      onModelReady: (CustomizeViewModel model) async {
        await model.intialize(
          userChoice: userChoice,
        );
      },
      builder: (
        BuildContext context,
        CustomizeViewModel model,
        Widget child,
      ) {
        _buildCheckBoxTile({
          @required String logoPath,
          @required String appName,
          @required bool value,
          @required void Function(bool) onChanged,
        }) {
          return Expanded(
            child: CheckboxListTile(
              activeColor: Theme.of(context).accentColor,
              title: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Image.asset(
                    logoPath,
                    width: blockSize(context) * 3,
                  ),
                  horizontalSpaceSmall(context),
                  Container(
                    child: Text(
                      appName,
                      style: TextStyle(
                        fontFamily: 'RobotoMono',
                        fontSize: blockSize(context) * 1.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              value: value,
              onChanged: onChanged,
            ),
          );
        }

        return Scaffold(
          body: SafeArea(
            child: Center(
              child: Container(
                padding: EdgeInsets.all(blockSize(context) * 2),
                child: Column(
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          'Customize',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: blockSize(context) * 4,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    verticalSpaceSmall(context),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: <Widget>[
                        Container(
                          width: blockSize(context) * 35,
                          child: TextField(
                            controller: model.chooseFolderController,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  20,
                                ),
                              ),
                              hintText: 'Please Choose Installation Location',
                              hintStyle: TextStyle(
                                fontFamily: 'RobotoMono',
                                fontSize: blockSize(context) * 1.5,
                                fontWeight: FontWeight.bold,
                                color: model.chooseFolderTextFieldHasError
                                    ? dangerColor
                                    : null,
                              ),
                            ),
                            style: TextStyle(
                              fontFamily: 'RobotoMono',
                              fontSize: blockSize(context) * 1.5,
                              fontWeight: FontWeight.bold,
                              color: model.chooseFolderTextFieldHasError
                                  ? dangerColor
                                  : null,
                            ),
                            enabled: false,
                          ),
                        ),
                        CustomButton(
                          text: 'Browse',
                          textStyle: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: blockSize(context) * 2,
                            fontWeight: FontWeight.bold,
                            color: textColorWhite,
                          ),
                          width: blockSize(context) * 15,
                          onPressed: () async {
                            await model.onBrowsePressed();
                          },
                        ),
                      ],
                    ),
                    verticalSpaceSmall(context),
                    Divider(
                      thickness: 2,
                      color: Theme.of(context).primaryColor,
                      indent: 30,
                      endIndent: 30,
                    ),
                    verticalSpaceSmall(context),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: blockSize(context) * 2.5,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          // Choices
                          Container(
                            height: blockSize(context) * 25,
                            child: ListView(
                              children: <Widget>[
                                Text(
                                  'Installation Mode:',
                                  textAlign: TextAlign.start,
                                  style: TextStyle(
                                    fontFamily: 'RobotoMono',
                                    fontSize: blockSize(context) * 2,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: RadioListTile<InstallMode>(
                                        activeColor:
                                            Theme.of(context).accentColor,
                                        title: Text(
                                          'Online (Download Latest)',
                                          style: TextStyle(
                                            fontFamily: 'RobotoMono',
                                            fontSize: blockSize(context) * 1.4,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        value: InstallMode.online,
                                        groupValue: model.installMode,
                                        onChanged: (InstallMode val) {
                                          model.setInstallMode(val);
                                        },
                                      ),
                                    ),
                                    Expanded(
                                      child: RadioListTile<InstallMode>(
                                        activeColor:
                                            Theme.of(context).accentColor,
                                        title: Text(
                                          'Local Folder (Offline)',
                                          style: TextStyle(
                                            fontFamily: 'RobotoMono',
                                            fontSize: blockSize(context) * 1.4,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        value: InstallMode.localFolder,
                                        groupValue: model.installMode,
                                        onChanged: (InstallMode val) {
                                          model.setInstallMode(val);
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                                if (model.installMode ==
                                    InstallMode.localFolder) ...[
                                  verticalSpaceSmall(context),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      Expanded(
                                        child: TextField(
                                          controller: model
                                              .localPackagesFolderController,
                                          decoration: InputDecoration(
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(15),
                                            ),
                                            hintText:
                                                'Select folder with downloaded SDKs/installers',
                                            hintStyle: TextStyle(
                                              fontFamily: 'RobotoMono',
                                              fontSize:
                                                  blockSize(context) * 1.3,
                                            ),
                                          ),
                                          enabled: false,
                                        ),
                                      ),
                                      horizontalSpaceSmall(context),
                                      CustomButton(
                                        text: 'Open Folder',
                                        textStyle: TextStyle(
                                          fontFamily: 'Roboto',
                                          fontSize: blockSize(context) * 1.5,
                                          fontWeight: FontWeight.bold,
                                          color: textColorWhite,
                                        ),
                                        width: blockSize(context) * 15,
                                        onPressed: () async {
                                          await model
                                              .onBrowseLocalPackagesPressed();
                                        },
                                      ),
                                    ],
                                  ),
                                  if (model.localScanResult != null)
                                    Padding(
                                      padding: EdgeInsets.only(top: 6),
                                      child: Text(
                                        'Detected ${model.localScanResult.foundCount} package(s): '
                                        '${model.localScanResult.flutterArchivePath != null ? "Flutter " : ""}'
                                        '${model.localScanResult.javaSdkPath != null ? "JDK " : ""}'
                                        '${model.localScanResult.androidCliToolsPath != null ? "Android-CLI " : ""}'
                                        '${model.localScanResult.vsCodePath != null ? "VSCode " : ""}'
                                        '${model.localScanResult.gitInstallerPath != null ? "Git" : ""}',
                                        style: TextStyle(
                                          fontFamily: 'RobotoMono',
                                          fontSize: blockSize(context) * 1.2,
                                          color: Theme.of(context).accentColor,
                                        ),
                                      ),
                                    ),
                                  verticalSpaceSmall(context),
                                ],
                                Text(
                                  'Choose apps & SDKs you need:',
                                  textAlign: TextAlign.start,
                                  style: TextStyle(
                                    fontFamily: 'RobotoMono',
                                    fontSize: blockSize(context) * 2,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Row(
                                  children: <Widget>[
                                    _buildCheckBoxTile(
                                      logoPath:
                                          'assets/images/app_logos/visual_studio_code_logo.png',
                                      appName: 'VS Code',
                                      value: model.installVisualStudioCode,
                                      onChanged:
                                          model.setInstallVisualStudioCode,
                                    ),
                                    _buildCheckBoxTile(
                                      logoPath:
                                          'assets/images/app_logos/android_studio_logo.png',
                                      appName: 'Android SDK (CLI)',
                                      value: model.installAndroidSdk,
                                      onChanged: model.setInstallAndroidSdk,
                                    ),
                                  ],
                                ),
                                Row(
                                  children: <Widget>[
                                    _buildCheckBoxTile(
                                      logoPath:
                                          'assets/images/app_logos/git_logo.png',
                                      appName: 'Java JDK (LTS)',
                                      value: model.installJavaSdk,
                                      onChanged: model.setInstallJavaSdk,
                                    ),
                                    _buildCheckBoxTile(
                                      logoPath:
                                          'assets/images/app_logos/git_logo.png',
                                      appName: 'Git',
                                      value: model.installGit,
                                      onChanged: model.setInstallGit,
                                    ),
                                  ],
                                ),
                                Row(
                                  children: <Widget>[
                                    _buildCheckBoxTile(
                                      logoPath:
                                          'assets/images/app_logos/android_studio_logo.png',
                                      appName: 'Android Studio (Full)',
                                      value: model.installAndroidStudio,
                                      onChanged: model.setInstallAndroidStudio,
                                    ),
                                    _buildCheckBoxTile(
                                      logoPath:
                                          'assets/images/app_logos/intellij_idea_logo.png',
                                      appName: 'IntelliJ IDEA',
                                      value: model.installIntelliJIDEA,
                                      onChanged: model.setInstallIntelliJIDEA,
                                    ),
                                  ],
                                ),
                                verticalSpaceSmall(context),
                                model.showAdvanced
                                    ? Column(
                                        children: <Widget>[
                                          Text(
                                            'Choose the Flutter channel you want to use:',
                                            textAlign: TextAlign.start,
                                            style: TextStyle(
                                              fontFamily: 'RobotoMono',
                                              fontSize: blockSize(context) * 2,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Row(
                                            children: <Widget>[
                                              Expanded(
                                                child: RadioListTile<
                                                    FlutterChannel>(
                                                  activeColor: Theme.of(context)
                                                      .accentColor,
                                                  title: Text(
                                                    'Stable',
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                      fontFamily: 'RobotoMono',
                                                      fontSize:
                                                          blockSize(context) *
                                                              1.5,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                  value: FlutterChannel.stable,
                                                  groupValue:
                                                      model.flutterChannel,
                                                  onChanged: (FlutterChannel
                                                      newValue) {
                                                    model.setFlutterChannel(
                                                      newValue,
                                                    );
                                                  },
                                                ),
                                              ),
                                              Expanded(
                                                child: RadioListTile<
                                                    FlutterChannel>(
                                                  activeColor: Theme.of(context)
                                                      .accentColor,
                                                  title: Text(
                                                    'Beta',
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                      fontFamily: 'RobotoMono',
                                                      fontSize:
                                                          blockSize(context) *
                                                              1.5,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                  value: FlutterChannel.beta,
                                                  groupValue:
                                                      model.flutterChannel,
                                                  onChanged: (FlutterChannel
                                                      newValue) {
                                                    model.setFlutterChannel(
                                                      newValue,
                                                    );
                                                  },
                                                ),
                                              ),
                                              Expanded(
                                                child: RadioListTile<
                                                    FlutterChannel>(
                                                  activeColor: Theme.of(context)
                                                      .accentColor,
                                                  title: Text(
                                                    'Dev',
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                      fontFamily: 'RobotoMono',
                                                      fontSize:
                                                          blockSize(context) *
                                                              1.5,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                  value: FlutterChannel.dev,
                                                  groupValue:
                                                      model.flutterChannel,
                                                  onChanged: (FlutterChannel
                                                      newValue) {
                                                    model.setFlutterChannel(
                                                      newValue,
                                                    );
                                                  },
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      )
                                    : Container(),
                                TextLink(
                                  model.showAdvanced
                                      ? 'Hide Advanced'
                                      : 'Show Advanced',
                                  style: TextStyle(
                                    color: textColorLink,
                                    fontFamily: 'RobotoMono',
                                    fontSize: blockSize(context) * 1.5,
                                  ),
                                  onPressed: () {
                                    model.setShowAdvanced(!model.showAdvanced);
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    ExpandedContainer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: <Widget>[
                        CustomButton(
                          text: 'Next',
                          textStyle: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: blockSize(context) * 2,
                            fontWeight: FontWeight.bold,
                            color: textColorWhite,
                          ),
                          width: blockSize(context) * 15,
                          onPressed: () {
                            if (model.chooseFolderController.text == null ||
                                model.installationPath == null ||
                                model.chooseFolderController.text.trim() ==
                                    '' ||
                                model.installationPath.trim() == '') {
                              model.setChooseFolderTextFieldHasError(true);

                              model.showSnackBar(
                                title: 'Error Occured',
                                message:
                                    'You have to choose an installation path!',
                              );

                              return;
                            }
                            if (model.installMode == InstallMode.localFolder &&
                                (model.localPackagesPath == null ||
                                    model.localPackagesPath.trim().isEmpty)) {
                              model.showSnackBar(
                                title: 'Missing Packages Folder',
                                message:
                                    'Please select the local folder containing your installers/SDKs.',
                              );
                              return;
                            }
                            model.setChooseFolderTextFieldHasError(false);

                            onNextPressed(
                              UserChoice(
                                installationPath: model.installationPath,
                                installVisualStudioCode:
                                    model.installVisualStudioCode,
                                installAndroidStudio:
                                    model.installAndroidStudio,
                                installIntelliJIDEA: model.installIntelliJIDEA,
                                installGit: model.installGit,
                                installJavaSdk: model.installJavaSdk,
                                installAndroidSdk: model.installAndroidSdk,
                                installMode: model.installMode,
                                localPackagesPath: model.localPackagesPath,
                                flutterChannel: model.flutterChannel,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    // ExpandedContainer(),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
