use crate::state::MonitorInfo;
use windows::Win32::Foundation::{BOOL, LPARAM, RECT};
use windows::Win32::Graphics::Gdi::{
    EnumDisplayMonitors, GetMonitorInfoW, HDC, HMONITOR, MONITORINFOEXW,
};
use windows::Win32::UI::HiDpi::{GetDpiForMonitor, MDT_EFFECTIVE_DPI};
use windows::Win32::UI::WindowsAndMessaging::{
    GetSystemMetrics, MONITORINFOF_PRIMARY, SM_CXSCREEN, SM_CYSCREEN,
};

struct EnumContext {
    monitors: Vec<MonitorInfo>,
}

unsafe extern "system" fn enum_monitor_proc(
    hmonitor: HMONITOR,
    _hdc: HDC,
    _lprect: *mut RECT,
    lparam: LPARAM,
) -> BOOL {
    let ctx = &mut *(lparam.0 as *mut EnumContext);
    let mut info = MONITORINFOEXW::default();
    info.monitorInfo.cbSize = std::mem::size_of::<MONITORINFOEXW>() as u32;

    if GetMonitorInfoW(hmonitor, &mut info as *mut MONITORINFOEXW as *mut _).as_bool() {
        let rc = info.monitorInfo.rcMonitor;
        let is_primary = (info.monitorInfo.dwFlags & MONITORINFOF_PRIMARY) != 0;

        let mut dpi_x: u32 = 96;
        let mut dpi_y: u32 = 96;
        let _ = GetDpiForMonitor(hmonitor, MDT_EFFECTIVE_DPI, &mut dpi_x, &mut dpi_y);
        let dpi_scale = (dpi_x as f32 / 96.0).max(1.0);

        let raw_name = String::from_utf16_lossy(
            &info
                .szDevice
                .iter()
                .take_while(|&&c| c != 0)
                .copied()
                .collect::<Vec<u16>>(),
        );
        let clean_name = raw_name.trim_start_matches(r"\\.\").to_string();

        ctx.monitors.push(MonitorInfo {
            id: 0,
            handle_raw: hmonitor.0 as isize,
            name: if clean_name.is_empty() {
                format!("显示器 {}", ctx.monitors.len() + 1)
            } else {
                clean_name
            },
            x: rc.left,
            y: rc.top,
            width: (rc.right - rc.left).max(1),
            height: (rc.bottom - rc.top).max(1),
            dpi_scale,
            is_primary,
        });
    }
    BOOL(1)
}

/// Enumerates all active Windows monitors with Per-Monitor DPI scaling.
/// Primary monitor is ordered first (`id = 0`), followed by left-to-right order.
pub fn enumerate_monitors() -> Vec<MonitorInfo> {
    let mut ctx = EnumContext {
        monitors: Vec::new(),
    };
    unsafe {
        let _ = EnumDisplayMonitors(
            HDC::default(),
            None,
            Some(enum_monitor_proc),
            LPARAM(&mut ctx as *mut EnumContext as isize),
        );
    }

    if ctx.monitors.is_empty() {
        let (w, h) = unsafe { (GetSystemMetrics(SM_CXSCREEN), GetSystemMetrics(SM_CYSCREEN)) };
        return vec![MonitorInfo {
            id: 0,
            handle_raw: 0,
            name: "主显示器".to_string(),
            x: 0,
            y: 0,
            width: w.max(1920),
            height: h.max(1080),
            dpi_scale: 1.0,
            is_primary: true,
        }];
    }

    ctx.monitors.sort_by(|a, b| {
        b.is_primary
            .cmp(&a.is_primary)
            .then(a.x.cmp(&b.x))
            .then(a.y.cmp(&b.y))
    });

    for (idx, m) in ctx.monitors.iter_mut().enumerate() {
        m.id = idx;
        m.name = if m.is_primary {
            format!("主屏 ({}) · {}×{}", m.name, m.width, m.height)
        } else {
            format!("副屏 {} ({}) · {}×{}", idx, m.name, m.width, m.height)
        };
    }

    ctx.monitors
}
