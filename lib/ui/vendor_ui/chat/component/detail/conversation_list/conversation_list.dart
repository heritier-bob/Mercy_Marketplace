import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_database/ui/firebase_animated_list.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../../core/vendor/constant/ps_dimens.dart';
import '../../../../../../core/vendor/provider/chat/chat_history_list_provider.dart';
import '../../../../../../core/vendor/provider/product/product_provider.dart';
import '../../../../../../core/vendor/utils/utils.dart';
import '../../../../../../core/vendor/viewobject/message.dart';
import '../../../../../../core/vendor/viewobject/product.dart';
import '../../../../../custom_ui/chat/component/detail/conversation_list/widgets/conversation_list_item.dart';
import '../../../../../custom_ui/chat/component/detail/conversation_list/widgets/date_widget.dart';

class ConversationList extends StatelessWidget {
  const ConversationList(
      {required this.messagesRef,
      required this.sessionId,
      required this.isUserOnline,
      required this.updateDataToFireBase,
      required this.insertDataToFireBase,
      required this.deleteDataToFireBase,
      required this.otherUserId});
  final DatabaseReference messagesRef;
  final String? sessionId;
  final String isUserOnline;
  final Function updateDataToFireBase;
  final Function insertDataToFireBase;
  final Function deleteDataToFireBase;
  final String? otherUserId;

  @override
  Widget build(BuildContext context) {
    String? lastTimeStamp;
    int? lastAddedDateTimeStamp;
    const bool _anchorToBottom = true;
    final ItemDetailProvider itemDetailProvider =
        Provider.of<ItemDetailProvider>(context);
    final ChatHistoryListProvider chatHistoryListProvider =
        Provider.of<ChatHistoryListProvider>(context);
    final Product itemDetail = itemDetailProvider.product;
    int _totalCount = 0;

    Future<void> _getTotalChildrenCount(String itemid) async {
      // MODIFICATION : Utilisation de Get au lieu de listen pour une performance accrue au démarrage
      final DatabaseEvent event = await messagesRef
          .child(sessionId!)
          .orderByChild('itemId')
          .equalTo(itemid)
          .once();

      final DataSnapshot snapshot = event.snapshot;
      final dynamic data = snapshot.value;

      if (data is Map) {
        _totalCount = data.length - 1;
      } else {
        _totalCount = 0;
      }

      chatHistoryListProvider.setTotalCount(_totalCount);
    }

    // MODIFICATION : Déclenchement immédiat au lieu d'attendre 2 secondes
    _getTotalChildrenCount(itemDetail.id!);

    return Flexible(
      child: Container(
        margin: const EdgeInsets.only(top: PsDimens.space16),
        child: FirebaseAnimatedList(
          key: const ValueKey<bool>(_anchorToBottom),
          query: messagesRef
              .child(sessionId!)
              .orderByChild('itemId')
              .equalTo(itemDetail.id),
          reverse: _anchorToBottom,
          sort: (DataSnapshot a, DataSnapshot b) {
            // OPTIMISATION : Accès direct à la valeur brute pour éviter le décodage JSON/Object à chaque comparaison (très lent)
            final Map<dynamic, dynamic>? valA = a.value as Map<dynamic, dynamic>?;
            final Map<dynamic, dynamic>? valB = b.value as Map<dynamic, dynamic>?;
            
            final dynamic addedA = valA?['addedDate'];
            final dynamic addedB = valB?['addedDate'];
            
            return addedB.toString().compareTo(addedA.toString());
          },
          itemBuilder: (BuildContext context, DataSnapshot snapshot,
              Animation<double> animation, int index) {
            // print('- - - - - - -  /nIndex : $index');

            bool isSameDate = false;
            final Message messages = Message().fromMap(snapshot.value)!;
            final String chatDateString =
                Utils.convertTimeStampToDate(messages.addedDateTimeStamp);
            if (index == 0 || lastTimeStamp == null) {
              lastTimeStamp = chatDateString;
              lastAddedDateTimeStamp = messages.addedDateTimeStamp;
            }
            final DateTime msgDate =
                Utils.getDateOnlyFromTimeStamp(messages.addedDateTimeStamp!);
            final DateTime lastDate =
                Utils.getDateOnlyFromTimeStamp(lastAddedDateTimeStamp!);

            if (lastTimeStamp == chatDateString ||
                msgDate.compareTo(lastDate) >= 0) {
              isSameDate = true;
            } else {
              isSameDate = false;
            }

            final Widget conversationListItem = CustomConversationListItem(
              messageObj: messages,
              updateDataToFireBase: updateDataToFireBase,
              insertDataToFireBase: insertDataToFireBase,
              deleteDataToFireBase: deleteDataToFireBase,
              index: index,
              isUserOnline: isUserOnline,
              otherUserId: otherUserId,
            );

            Widget _dateWidget = const SizedBox();
            if (!isSameDate) {
              _dateWidget =
                  CustomDateWidget(lastTimeStamp: lastTimeStamp ?? '');

              lastTimeStamp = chatDateString;
              lastAddedDateTimeStamp = messages.addedDateTimeStamp;
            }

            if (msgDate.compareTo(lastDate) >= 0) {
              lastTimeStamp = chatDateString;
              lastAddedDateTimeStamp = messages.addedDateTimeStamp;
            }

            return Selector<ChatHistoryListProvider, int>(
                selector:
                    (BuildContext context, ChatHistoryListProvider provider) =>
                        provider.totalCount,
                builder: (BuildContext context, int totalCount, Widget? child) {
                  final bool isLastIndex = index == totalCount;

                  return isSameDate
                      ? Column(
                          children: <Widget>[
                            if (isLastIndex) ...<Widget>[
                              CustomDateWidget(
                                  lastTimeStamp: lastTimeStamp ?? '')
                            ],
                            conversationListItem,
                          ],
                        )
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            if (isLastIndex) ...<Widget>[
                              CustomDateWidget(
                                  lastTimeStamp: lastTimeStamp ?? '')
                            ],
                            conversationListItem,
                            _dateWidget,
                          ],
                        );
                });
          },
        ),
      ),
    );
  }
}
