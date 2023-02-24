import 'dart:async';

import 'channel.dart';

class ChannelCommunication<In, Out, Return> extends Stream<Out> implements Sink<In> {
  final Channel<In, dynamic, Return> input;
  final Channel<dynamic, Out, Return> output;

  ChannelCommunication(this.input, this.output);

  

  /*  -= Sink - Input =-  */

  @override void add(In data) => input.add(data);
  @override void close() => input.close();

  /*  -= Stream - Output =-  */
  
  @override 
  StreamSubscription<Out> listen(
    void Function(Out event)? onData, {
      Function? onError,
      void Function()? onDone,
      bool? cancelOnError
    }
  ) => output.listen(onData, onError: onError, onDone: onDone, cancelOnError: cancelOnError);
}