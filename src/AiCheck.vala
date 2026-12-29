/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 * SPDX-FileCopyrightText: 2026 Orbylis Desktop
 */

// This app is made entirely of AI. Whether AI is on is one global per-user setting (org.orbylis.ai, key "enabled").
// When it is off the app quits at once, without a window, so nothing shows that it exists. A native install reads the
// setting directly; a Flatpak asks the model service. An answer that does not come in time counts as off.
namespace Drift.AiCheck {
    public async bool is_on () {
        var source = SettingsSchemaSource.get_default ();
        if (Environment.get_variable ("ORBYLIS_MODELS_SOCKET") == null && source != null
            && source.lookup ("org.orbylis.ai", true) != null) {
            return new Settings ("org.orbylis.ai").get_boolean ("enabled");
        }
        var cancel = new Cancellable ();
        var timed_out = false;
        var timer = Timeout.add_seconds (8, () => {
            timed_out = true;
            cancel.cancel ();
            return Source.REMOVE;
        });
        var enabled = yield new Marble.ModelsClient ().is_enabled (cancel);
        if (!timed_out) Source.remove (timer);
        return enabled && !timed_out;
    }
}
