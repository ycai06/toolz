use super::*;
#[derive(Clone, Default, Debug, PartialEq, Serialize, Deserialize)]
pub struct Settings {}
pub fn trigger(action: &str) -> Result<()> {
    if !matches!(action, "record" | "screenshot") {
        return Err("Unsupported action on macOS".into());
    }
    Command::new("/usr/bin/open")
        .arg("/System/Applications/Utilities/Screenshot.app")
        .status()
        .map_err(|e| e.to_string())?
        .success()
        .then_some(())
        .ok_or("Cannot open Screenshot".into())
}
#[derive(Default)]
pub struct Hub {
    error: String,
}
impl Hub {
    pub fn new(_: &Context, _: &Settings, _: &Path, _: bool) -> Self {
        Self::default()
    }
    pub fn sync(&mut self, _: &Context, _: &Settings, _: &Path, _: bool) {}
    pub fn running(&self) -> (bool, bool) {
        (false, false)
    }
    pub fn quit(&self) {}
    pub fn ui(&mut self, ui: &mut Ui, en: bool, _: bool, _: &mut Settings) {
        ui.label(tr(en,"Vyber oblast a místo uložení v nabídce Volby.","Choose a capture or recording mode in the macOS toolbar. Use Options to set the save location and microphone."));
        if ui
            .button(tr(
                en,
                "Otevřít snímek obrazovky",
                "Open macOS Screenshot toolbar",
            ))
            .clicked()
        {
            self.error = trigger("record").err().unwrap_or_default();
        }
        ui.colored_label(RED, &self.error);
    }
}
#[derive(Default)]
pub struct Shot;
impl Shot {
    pub fn active(&self) -> bool {
        false
    }
    pub fn ui(&mut self, ui: &mut Ui, en: bool, _: &Path, hub: &mut Hub, s: &mut Settings) {
        hub.ui(ui, en, false, s)
    }
}
pub struct Frames;
impl Frames {
    pub fn open(_: &super::colour::Output) -> Result<Self> {
        Err("Remote display unavailable on macOS".into())
    }
    pub fn next(&mut self) -> Option<Vec<u8>> {
        None
    }
}
