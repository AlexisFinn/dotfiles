import QtQuick

// A straight stroke in the colours of the jellyfish, from green at its start to magenta at its
// end: along its width, or down its height when `vertical`.
Rectangle {
    property bool vertical: false

    gradient: Gradient {
        orientation: vertical ? Gradient.Vertical : Gradient.Horizontal
        GradientStop { position: 0; color: Theme.green }
        GradientStop { position: 0.3; color: Theme.yellow }
        GradientStop { position: 0.55; color: Theme.orange }
        GradientStop { position: 0.78; color: Theme.pink }
        GradientStop { position: 1; color: Theme.magenta }
    }
}
