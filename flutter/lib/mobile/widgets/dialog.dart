// Modified by Yuankong fork (2027-01-01): P2-3/P2-4/P2-5 simple server config dialog with connection test and collapsed advanced fields.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:flutter_hbb/common/widgets/api_server_warning.dart';
import 'package:flutter_hbb/common/widgets/setting_widgets.dart';
import 'package:flutter_hbb/common/widgets/toolbar.dart';
import 'package:get/get.dart';

import '../../common.dart';
import '../../models/platform_model.dart';

void _showSuccess() {
  showToast(translate("Successful"));
}

void setTemporaryPasswordLengthDialog(
    OverlayDialogManager dialogManager) async {
  List<String> lengths = ['6', '8', '10'];
  String length = await bind.mainGetOption(key: "temporary-password-length");
  var index = lengths.indexOf(length);
  if (index < 0) index = 0;
  length = lengths[index];
  dialogManager.show((setState, close, context) {
    setLength(newValue) {
      final oldValue = length;
      if (oldValue == newValue) return;
      setState(() {
        length = newValue;
      });
      bind.mainSetOption(key: "temporary-password-length", value: newValue);
      bind.mainUpdateTemporaryPassword();
      Future.delayed(Duration(milliseconds: 200), () {
        close();
        _showSuccess();
      });
    }

    return CustomAlertDialog(
      title: Text(translate("Set one-time password length")),
      content: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: lengths
              .map(
                (value) => Row(
                  children: [
                    Text(value),
                    Radio(
                        value: value, groupValue: length, onChanged: setLength),
                  ],
                ),
              )
              .toList()),
    );
  }, backDismiss: true, clickMaskDismiss: true);
}

void showServerSettings(OverlayDialogManager dialogManager,
    void Function(VoidCallback) setState) async {
  Map<String, dynamic> options = {};
  try {
    options = jsonDecode(await bind.mainGetOptions());
  } catch (e) {
    print("Invalid server config: $e");
  }
  showServerSettingsWithValue(
      ServerConfig.fromOptions(options), dialogManager, setState);
}

void showServerSettingsWithValue(
    ServerConfig serverConfig,
    OverlayDialogManager dialogManager,
    void Function(VoidCallback)? upSetState) async {
  const labelWidth = 120.0;
  const labelSpacing = 8.0;
  var isInProgress = false;
  final idCtrl = TextEditingController(text: serverConfig.idServer);
  final relayCtrl = TextEditingController(text: serverConfig.relayServer);
  final apiCtrl = TextEditingController(text: serverConfig.apiServer);
  final keyCtrl = TextEditingController(text: serverConfig.key);

  RxString idServerMsg = ''.obs;
  RxString relayServerMsg = ''.obs;
  RxString apiServerMsg = ''.obs;

  final controllers = [idCtrl, relayCtrl, apiCtrl, keyCtrl];
  final errMsgs = [
    idServerMsg,
    relayServerMsg,
    apiServerMsg,
  ];

  dialogManager.show((setState, close, context) {
    Future<bool> submit() async {
      setState(() {
        isInProgress = true;
      });
      bool ret = await setServerConfig(
          null,
          errMsgs,
          ServerConfig(
              idServer: idCtrl.text.trim(),
              relayServer: relayCtrl.text.trim(),
              apiServer: apiCtrl.text.trim(),
              key: keyCtrl.text.trim()));
      setState(() {
        isInProgress = false;
      });
      return ret;
    }

    Widget buildField(
        String label, TextEditingController controller, String errorMsg,
        {String? Function(String?)? validator, bool autofocus = false}) {
      if (isDesktop || isWeb) {
        return Row(
          children: [
            SizedBox(
              width: labelWidth,
              child: Text(label),
            ),
            SizedBox(width: labelSpacing),
            Expanded(
              child: serverSettingsTextFormField(
                label: label,
                controller: controller,
                errorMsg: errorMsg,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                showLabelText: false,
                validator: validator,
                autofocus: autofocus,
              ).workaroundFreezeLinuxMint(),
            ),
          ],
        );
      }

      return serverSettingsTextFormField(
        label: label,
        controller: controller,
        errorMsg: errorMsg,
        validator: validator,
      ).workaroundFreezeLinuxMint();
    }

    return CustomAlertDialog(
      title: Row(
        children: [
          Expanded(child: Text(translate('ID/Relay Server'))),
          ...ServerConfigImportExportWidgets(controllers, errMsgs),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 500),
        child: Form(
          child: Obx(() => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  buildField(translate('ID Server'), idCtrl, idServerMsg.value,
                      autofocus: true),
                  SizedBox(height: 8),
                  if (!isIOS && !isWeb) ...[
                    buildField(translate('Relay Server'), relayCtrl,
                        relayServerMsg.value),
                    SizedBox(height: 8),
                  ],
                  buildField(
                    translate('API Server'),
                    apiCtrl,
                    apiServerMsg.value,
                    validator: (v) {
                      if (v != null && v.isNotEmpty) {
                        if (!(v.startsWith('http://') ||
                            v.startsWith("https://"))) {
                          return translate("invalid_http");
                        }
                      }
                      return null;
                    },
                  ),
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: isDesktop || isWeb ? labelWidth + labelSpacing : 0,
                    ),
                    child: ApiServerWarning(
                      controller: apiCtrl,
                      idController: idCtrl,
                      message: translate('api_server_connection_tip'),
                      emptyMessage: translate('api_server_empty_tip'),
                    ),
                  ),
                  SizedBox(height: 8),
                  buildField('Key', keyCtrl, ''),
                  if (isInProgress)
                    Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: LinearProgressIndicator(),
                    ),
                ],
              )),
        ),
      ),
      actions: [
        dialogButton('Cancel', onPressed: () {
          close();
        }, isOutline: true),
        dialogButton(
          'OK',
          onPressed: () async {
            if (await submit()) {
              close();
              showToast(translate('Successful'));
              upSetState?.call(() {});
            } else {
              showToast(translate('Failed'));
            }
          },
        ),
      ],
    );
  });
}

TextFormField serverSettingsTextFormField({
  required String label,
  required TextEditingController controller,
  required String errorMsg,
  String? Function(String?)? validator,
  bool autofocus = false,
  bool showLabelText = true,
  EdgeInsetsGeometry? contentPadding,
}) {
  return TextFormField(
    controller: controller,
    decoration: InputDecoration(
      labelText: showLabelText ? label : null,
      errorText: errorMsg.isEmpty ? null : errorMsg,
      contentPadding: contentPadding,
    ),
    validator: validator,
    autofocus: autofocus,
    keyboardType: TextInputType.visiblePassword,
    textCapitalization: TextCapitalization.none,
    autocorrect: false,
    enableSuggestions: false,
    smartDashesType: SmartDashesType.disabled,
    smartQuotesType: SmartQuotesType.disabled,
    enableIMEPersonalizedLearning: false,
    spellCheckConfiguration: const SpellCheckConfiguration.disabled(),
  );
}

void setPrivacyModeDialog(
  OverlayDialogManager dialogManager,
  List<TToggleMenu> privacyModeList,
  RxString privacyModeState,
) async {
  dialogManager.dismissAll();
  dialogManager.show((setState, close, context) {
    return CustomAlertDialog(
      title: Text(translate('Privacy mode')),
      content: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: privacyModeList
              .map((value) => CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                    title: value.child,
                    value: value.value,
                    onChanged: value.onChanged,
                  ))
              .toList()),
    );
  }, backDismiss: true, clickMaskDismiss: true);
}

// Modified by Yuankong fork (2027-01-01): P2-3/P2-4/P2-5 simple server config with connection test and collapsed advanced fields.

Future<String> _testTcpReachable(String value, int defaultPort) async {
  var s = value.trim();
  if (s.isEmpty) return '';
  final idx = s.indexOf('://');
  if (idx > 0) s = s.substring(idx + 3);
  final slash = s.indexOf('/');
  if (slash >= 0) s = s.substring(0, slash);
  var host = s;
  var port = defaultPort;
  if (s.startsWith('[')) {
    final end = s.indexOf(']');
    if (end > 0) {
      host = s.substring(1, end);
      if (s.length > end + 2 && s[end + 1] == ':') {
        port = int.tryParse(s.substring(end + 2)) ?? defaultPort;
      }
    }
  } else if (s.split(':').length == 2) {
    final parts = s.split(':');
    host = parts[0];
    port = int.tryParse(parts[1]) ?? defaultPort;
  }
  if (host.isEmpty) return '地址无效';
  try {
    final socket =
        await Socket.connect(host, port, timeout: const Duration(seconds: 4));
    socket.destroy();
    return '';
  } catch (_) {
    return '无法连接 $host:$port';
  }
}

String _validateServerKey(String key) {
  if (key.isEmpty) return '';
  try {
    final bytes = base64Decode(base64.normalize(key));
    if (bytes.length != 32) return 'Key 长度不正确';
  } catch (_) {
    return 'Key 格式无效（应为 Base64）';
  }
  return '';
}

/// Accepts a server host, an invite/config string or a QR config payload.
ServerConfig? parseServerInput(String raw) {
  final t = raw.trim();
  if (t.isEmpty) return null;
  final cfgIdx = t.indexOf('config=');
  if (cfgIdx >= 0) {
    try {
      final sc = ServerConfig.decode(t.substring(cfgIdx + 7));
      if (sc.idServer.isNotEmpty) return sc;
    } catch (_) {}
  }
  try {
    final sc = ServerConfig.decode(t);
    if (sc.idServer.isNotEmpty) return sc;
  } catch (_) {}
  if (t.contains('://')) {
    try {
      final u = Uri.parse(t);
      if (u.host.isNotEmpty) {
        final hp = u.hasPort ? '${u.host}:${u.port}' : u.host;
        return ServerConfig(
            idServer: hp,
            relayServer: u.queryParameters['relay'] ?? '',
            apiServer: '',
            key: u.queryParameters['key'] ?? '');
      }
    } catch (_) {}
    return null;
  }
  if (RegExp(r'^[A-Za-z0-9._\-]+(:\d+)?$').hasMatch(t)) {
    return ServerConfig(idServer: t);
  }
  return null;
}

void showSimpleServerSettings(OverlayDialogManager dialogManager,
    void Function(VoidCallback)? upSetState) async {
  Map<String, dynamic> options = {};
  try {
    options = jsonDecode(await bind.mainGetOptions());
  } catch (e) {
    print("Invalid server config: $e");
  }
  showSimpleServerSettingsWithValue(
      ServerConfig.fromOptions(options), dialogManager, upSetState);
}

void showSimpleServerSettingsWithValue(ServerConfig serverConfig,
    OverlayDialogManager dialogManager, void Function(VoidCallback)? upSetState) {
  final inputCtrl = TextEditingController(text: serverConfig.idServer);
  final idCtrl = TextEditingController(text: serverConfig.idServer);
  final relayCtrl = TextEditingController(text: serverConfig.relayServer);
  final apiCtrl = TextEditingController(text: serverConfig.apiServer);
  final keyCtrl = TextEditingController(text: serverConfig.key);
  var advanced = false;
  var busy = false;
  var testing = false;
  var testOk = false;
  var parsedInvite = false;
  String testMsg = '';
  String parseMsg = '';

  dialogManager.show((setState, close, context) {
    void applyParsed(ServerConfig sc, {bool fromInput = false}) {
      if (isIOS || isWeb) sc.relayServer = '';
      idCtrl.text = sc.idServer;
      relayCtrl.text = sc.relayServer;
      apiCtrl.text = sc.apiServer;
      keyCtrl.text = sc.key;
      if (!fromInput) inputCtrl.text = sc.idServer;
      parsedInvite = true;
      parseMsg = '已解析：ID 服务器 ${sc.idServer}'
          '${sc.relayServer.isNotEmpty ? '，中继 ${sc.relayServer}' : ''}'
          '${sc.key.isNotEmpty ? '，Key 已填' : ''}';
      testMsg = '';
    }

    void parseInput() {
      final sc = parseServerInput(inputCtrl.text);
      if (sc == null) {
        parsedInvite = false;
        parseMsg = '无法识别：请输入服务器地址（如 1.2.3.4）或粘贴邀请码';
      } else {
        applyParsed(sc, fromInput: true);
      }
      setState(() {});
    }

    Future<void> runTest() async {
      setState(() {
        testing = true;
        testMsg = '';
      });
      final errs = <String>[];
      final idErr = await _testTcpReachable(idCtrl.text, 21116);
      if (idErr.isNotEmpty) errs.add('ID 服务器$idErr');
      if (!isIOS && !isWeb && relayCtrl.text.trim().isNotEmpty) {
        final rErr = await _testTcpReachable(relayCtrl.text, 21117);
        if (rErr.isNotEmpty) errs.add('中继服务器$rErr');
      }
      final kErr = _validateServerKey(keyCtrl.text.trim());
      if (kErr.isNotEmpty) errs.add(kErr);
      setState(() {
        testing = false;
        testOk = errs.isEmpty;
        testMsg = errs.isEmpty
            ? '测试通过：服务器可达${keyCtrl.text.trim().isNotEmpty ? '，Key 格式有效' : ''}'
            : '测试失败：${errs.join('；')}';
      });
    }

    Future<void> save() async {
      if (busy) return;
      if (!parsedInvite && inputCtrl.text.trim() != idCtrl.text.trim()) {
        final sc = parseServerInput(inputCtrl.text);
        if (sc != null) applyParsed(sc, fromInput: true);
      }
      final sc = ServerConfig(
          idServer: idCtrl.text.trim(),
          relayServer: relayCtrl.text.trim(),
          apiServer: apiCtrl.text.trim(),
          key: keyCtrl.text.trim());
      final kErr = _validateServerKey(sc.key);
      if (kErr.isNotEmpty) {
        setState(() {
          advanced = true;
          testOk = false;
          testMsg = kErr;
        });
        return;
      }
      setState(() {
        busy = true;
      });
      final ok = await setServerConfig(null, null, sc);
      setState(() {
        busy = false;
      });
      if (ok) {
        close();
        showToast(translate('Successful'));
        upSetState?.call(() {});
      } else {
        showToast(translate('Failed'));
      }
    }

    return CustomAlertDialog(
      title: const Text('服务器'),
      content: ConstrainedBox(
        constraints: BoxConstraints(minWidth: isDesktop || isWeb ? 500 : 260),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: inputCtrl,
              autofocus: true,
              decoration: InputDecoration(
                labelText: '服务器地址 / 邀请码',
                hintText: '例如 1.2.3.4:21116 或粘贴邀请码',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.paste),
                  tooltip: '粘贴并解析',
                  onPressed: () async {
                    final data = await Clipboard.getData(Clipboard.kTextPlain);
                    final text = data?.text?.trim() ?? '';
                    if (text.isEmpty) {
                      setState(() {
                        parseMsg = '剪贴板为空';
                      });
                      return;
                    }
                    inputCtrl.text = text;
                    parseInput();
                  },
                ),
              ),
              onSubmitted: (_) => parseInput(),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: parseInput,
                child: const Text('解析'),
              ),
            ),
            if (parseMsg.isNotEmpty)
              Text(parseMsg,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600])),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () {
                  final sc = ServerConfig(
                      idServer: idCtrl.text.trim(),
                      relayServer: relayCtrl.text.trim(),
                      apiServer: apiCtrl.text.trim(),
                      key: keyCtrl.text.trim());
                  if (sc.idServer.isEmpty) {
                    showToast('请先填写服务器地址');
                    return;
                  }
                  showServerInviteDialog(sc, dialogManager);
                },
                icon: const Icon(Icons.qr_code, size: 18),
                label: const Text('生成邀请码 / 二维码'),
              ),
            ),
            Row(children: [
              OutlinedButton.icon(
                onPressed: (busy || testing) ? null : runTest,
                icon: const Icon(Icons.network_check, size: 18),
                label: const Text('测试连接'),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => setState(() {
                  advanced = !advanced;
                }),
                child: Text(advanced ? '收起高级' : '高级'),
              ),
            ]),
            if (testing) const LinearProgressIndicator(),
            if (testMsg.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(testMsg,
                    style: TextStyle(
                        fontSize: 12,
                        color: testOk ? Colors.green : Colors.red)),
              ),
            if (advanced) ...[
              const SizedBox(height: 8),
              serverSettingsTextFormField(
                  label: translate('ID Server'),
                  controller: idCtrl,
                  errorMsg: ''),
              const SizedBox(height: 8),
              if (!isIOS && !isWeb) ...[
                serverSettingsTextFormField(
                    label: translate('Relay Server'),
                    controller: relayCtrl,
                    errorMsg: ''),
                const SizedBox(height: 8),
              ],
              serverSettingsTextFormField(
                  label: translate('API Server'),
                  controller: apiCtrl,
                  errorMsg: ''),
              const SizedBox(height: 8),
              serverSettingsTextFormField(
                  label: 'Key', controller: keyCtrl, errorMsg: ''),
              const SizedBox(height: 4),
              Text('中继地址不填时使用 ID 服务器同一主机的 21117 端口。',
                  style: TextStyle(fontSize: 11, color: Colors.grey[600])),
            ],
          ],
        ),
      ),
      actions: [
        dialogButton('Cancel', onPressed: () => close(), isOutline: true),
        dialogButton('Save', onPressed: save),
      ],
    );
  }, backDismiss: true, clickMaskDismiss: true);
}

void showServerInviteDialog(
    ServerConfig serverConfig, OverlayDialogManager dialogManager) {
  final invite = 'config=${serverConfig.encode()}';
  dialogManager.show((setState, close, context) {
    return CustomAlertDialog(
      title: const Text('服务器邀请码'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(8),
            child: QrImageView(
              backgroundColor: Colors.white,
              data: invite,
              version: QrVersions.auto,
              size: 200,
              gapless: false,
            ),
          ),
          const SizedBox(height: 8),
          SelectableText(invite,
              style: const TextStyle(fontSize: 11),
              textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text('对方扫码，或在服务器设置中粘贴邀请码即可自动填充。',
              style: TextStyle(fontSize: 11, color: Colors.grey[600])),
        ],
      ),
      actions: [
        dialogButton('关闭', onPressed: () => close(), isOutline: true),
        dialogButton('复制', onPressed: () {
          Clipboard.setData(ClipboardData(text: invite));
          showToast(translate('Successful'));
        }),
      ],
    );
  }, backDismiss: true, clickMaskDismiss: true);
}
