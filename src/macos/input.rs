// Fail closed for Linux virtual devices. The catalog excludes their tools.
use quant::engine::Result;
pub const SETUP: &str = "Virtual input is unavailable on macOS.";
pub const BTN_LEFT: u16 = 0;
pub const BTN_RIGHT: u16 = 1;
pub const BTN_MIDDLE: u16 = 2;
pub struct Device;
impl Device {
    pub fn touchpad() -> Result<Self> {
        Err(SETUP.into())
    }
    pub fn pointer() -> Result<Self> {
        Err(SETUP.into())
    }
    pub fn jump(&mut self, _: f32, _: f32) -> Result<()> {
        Err(SETUP.into())
    }
    pub fn tap(&mut self, _: u16) -> Result<()> {
        Err(SETUP.into())
    }
}
pub fn remote(_: &mut Device, _: &serde_json::Value) -> Result<()> {
    Err(SETUP.into())
}
pub struct Combo;
impl Combo {
    pub fn parse(_: &str) -> Option<Self> {
        None
    }
}
pub struct Watcher;
pub fn watch(_: Vec<(Combo, usize)>, _: impl Fn(usize)) -> Result<Watcher> {
    Err(SETUP.into())
}
