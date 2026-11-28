polkit.addRule(function (action, subject) {
    if (action.id == "dev.duxlabs.dms.battery-threshold.apply" &&
        action.lookup("program") == "/usr/local/libexec/dms-battery-threshold" &&
        subject.active === true &&
        subject.user == "anifyuli") {
        return polkit.Result.YES;
    }
});
