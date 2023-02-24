[![Pub.dev package](https://img.shields.io/badge/pub.dev-channel__group-blue)](https://pub.dev/packages/channel_group)
[![GitHub repository](https://img.shields.io/badge/GitHub-ChannelGroup--dart-blue?logo=github)](https://github.com/DrafaKiller/ChannelGroup-dart)

# Channel Group

Communication channel, that bundles a sink and a stream. Wrapper with convenient functionalities.

Essentially it is a wrapper that acts as a sink and a stream, with additional logic.

## Features

- Allows the input/sink type to be different from the output/stream type, simplifying the entry point.
- Handling of "replies", allowing it to be used as a request-response channel.

## Getting Started 

```
dart pub add channel_group
```

And import the package:

```dart
import 'package:channel_group/channel_group.dart';
```

## Usage

Create a channel using a sink and a stream.

Actions add extra functionality using the data returned by `.on()`.

```dart
final channel = Channel(
  sink, stream,
  action: (String data) => print('Action using "$data"')
);
```

### Listening for data

Listen to the channel with `.on()`, this will enable you to run extra actions with the returning data, like a "reply".

```dart
final subscription = channel.on((data) {
  print('Data received "$data"');
  return 'New action using "$data"';
});

subscription.cancel();
```

You can also use `.once()` to listen to the channel only once.

> **Note:** 
> The channel can be used just like a stream, with `.listen()`.

### Channel Controller

Create a channel using `ChannelController`, creating a channel that handles the sink and stream, by itself.
Abstracting the sink and stream creation.

A controller needs a function that transforms the input/sink data type into the output/stream data type.

```dart
final channel = ChannelController<int, String, void>(
  (int id) => 'User $id',
);
```

In addition, it offers callbacks and the ability to append and prepend them.

```dart
final channel = ChannelController<int, String, void>(
  (int id) => 'User $id',
  
  onAdded: (id) => print('User $id added'),
  onData: (user) => print('User "$user" received'),
  onListen: (subscription) => print('Channel listened'),
  onClose: () => print('Channel closed'),
);
```

## Example

<details>
  <summary>User Channel <code>(/example/main.dart)</code></summary>
    
  ```dart
  import 'package:channel_group/channel_group.dart'; 

  final users = <User>{
    User(1, 'John'),
    User(2, 'Tom', muted: true),
    User(3, 'Alex'),
  };

  void main() {
    final channel = ChannelController<int, User, String>(
      (id) => users.firstWhere((user) => user.id == id),
      action: (message, user, channel) => user.say(message),
    );

    channel.where((user) => !user.muted).on((user) => 'Hello!');

    channel.add(1);
    channel.add(2);
    channel.add(3);
  }

  /* -= Models =- */

  class User {
    final int id;
    final String name;
    final bool muted;

    User(this.id, this.name, { this.muted = false });

    void say(String message) => print('User $id says "$message"');
  }
  ```
</details>

## Contributing

Contributions are welcome! Please open an [issue](https://github.com/DrafaKiller/ChannelGroup-dart/issues) or [pull request](https://github.com/DrafaKiller/ChannelGroup-dart/pulls) if you find a bug or have a feature request.
