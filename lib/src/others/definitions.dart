part of '../channel.dart';

/* -= Channels =- */

typedef SingleChannel<InOut> = Channel<InOut, InOut, InOut>;

/* -= Channel Callbacks =- */

typedef ChannelCallback<Out, Return> = FutureOr<Return?> Function(Out data);
typedef ChannelTransformer<In, Out> = Out Function(In data);
typedef ChannelAction<In, Out, Return> = void Function(Return data, Out output, Channel<In, Out, Return> channel);

/* -= Controller Callbacks =- */

typedef ChannelInputCallback<In> = void Function(In input);
typedef ChannelOutputCallback<Out> = void Function(Out output);
typedef ChannelListenCallback<Out> = void Function(StreamSubscription<Out> subscription);
typedef ChannelCloseCallback = void Function();
