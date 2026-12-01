use windows::Win32::Foundation::{BOOL, HWND, POINT, RECT};
use windows::Win32::Graphics::Dwm::{
    DwmSetWindowAttribute, DWMNCRP_DISABLED, DWMWA_BORDER_COLOR, DWMWA_NCRENDERING_POLICY,
    DWMWA_USE_IMMERSIVE_DARK_MODE, DWMWA_WINDOW_CORNER_PREFERENCE, DWMWCP_DONOTROUND,
};
use windows::Win32::UI::WindowsAndMessaging::{
    GetWindowLongPtrW, GetWindowRect, IsWindowVisible, SetWindowDisplayAffinity,
    SetWindowLongPtrW, SetWindowPos, GWL_EXSTYLE, HWND_TOPMOST, SWP_FRAMECHANGED, SWP_NOACTIVATE,
    SWP_NOMOVE, SWP_NOSIZE, SWP_NOZORDER, WDA_EXCLUDEFROMCAPTURE, WDA_NONE, WS_EX_LAYERED,
    WS_EX_NOACTIVATE, WS_EX_TOOLWINDOW, WS_EX_TRANSPARENT,
};

/// Excludes or includes a window from Windows screen capture (OBS / 抖音直播伴侣 / WGC / BitBlt).
pub fn set_window_exclude_from_capture(hwnd: HWND, exclude: bool) -> bool {
    if hwnd.0.is_null() {
        return false;
    }
    let affinity = if exclude {
        WDA_EXCLUDEFROMCAPTURE
    } else {
        WDA_NONE
    };
    unsafe { SetWindowDisplayAffinity(hwnd, affinity).is_ok() }
}

/// Applies non-activating, topmost, tool-window extended styles so clicking the toolbar
/// never steals keyboard/window focus from full-screen PPT, IDEs, or games.
pub fn apply_toolbar_no_activate(hwnd: HWND) {
    if hwnd.0.is_null() {
        return;
    }
    unsafe {
        let ex_style = GetWindowLongPtrW(hwnd, GWL_EXSTYLE);
        let next = ex_style | (WS_EX_NOACTIVATE.0 as isize) | (WS_EX_TOOLWINDOW.0 as isize);
        SetWindowLongPtrW(hwnd, GWL_EXSTYLE, next);
        let _ = SetWindowPos(
            hwnd,
            HWND_TOPMOST,
            0,
            0,
            0,
            0,
            SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE | SWP_FRAMECHANGED,
        );
    }
}

/// Disables OS non-client drop shadow, Win11 corner rounding, and system border on the
/// transparent frameless toolbar HWND so no stray DWM outline appears around the capsule.
pub fn disable_window_dwm_frame_effects(hwnd: HWND) {
    if hwnd.0.is_null() {
        return;
    }
    unsafe {
        let nc_policy = DWMNCRP_DISABLED.0 as u32;
        let _ = DwmSetWindowAttribute(
            hwnd,
            DWMWA_NCRENDERING_POLICY,
            &nc_policy as *const _ as *const _,
            std::mem::size_of::<u32>() as u32,
        );
        let corner_pref = DWMWCP_DONOTROUND.0 as u32;
        let _ = DwmSetWindowAttribute(
            hwnd,
            DWMWA_WINDOW_CORNER_PREFERENCE,
            &corner_pref as *const _ as *const _,
            std::mem::size_of::<u32>() as u32,
        );
        // DWMWA_COLOR_NONE = 0xFFFFFFFE
        let border_none: u32 = 0xFFFF_FFFE;
        let _ = DwmSetWindowAttribute(
            hwnd,
            DWMWA_BORDER_COLOR,
            &border_none as *const _ as *const _,
            std::mem::size_of::<u32>() as u32,
        );
    }
}

/// Switches the native Win32 titlebar immersive dark/light theme for standard windows (e.g. Settings).
pub fn apply_window_titlebar_theme(hwnd: HWND, dark: bool) {
    if hwnd.0.is_null() {
        return;
    }
    unsafe {
        let use_dark = BOOL::from(dark);
        let _ = DwmSetWindowAttribute(
            hwnd,
            DWMWA_USE_IMMERSIVE_DARK_MODE,
            &use_dark as *const _ as *const _,
            std::mem::size_of::<BOOL>() as u32,
        );
    }
}

/// Toggles `WS_EX_LAYERED | WS_EX_TRANSPARENT` on the native overlay window for
/// genuine cross-process click-through vs drawing capture.
pub fn set_overlay_click_through(hwnd: HWND, click_through: bool) {
    if hwnd.0.is_null() {
        return;
    }
    unsafe {
        let ex_style = GetWindowLongPtrW(hwnd, GWL_EXSTYLE);
        let mask = (WS_EX_LAYERED.0 | WS_EX_TRANSPARENT.0) as isize;
        let next = if click_through {
            ex_style | mask
        } else {
            ex_style & !mask
        };
        if next != ex_style {
            SetWindowLongPtrW(hwnd, GWL_EXSTYLE, next);
            let _ = SetWindowPos(
                hwnd,
                HWND::default(),
                0,
                0,
                0,
                0,
                SWP_NOMOVE | SWP_NOSIZE | SWP_NOZORDER | SWP_NOACTIVATE | SWP_FRAMECHANGED,
            );
        }
    }
}

/// Enforces strict topmost window stacking:
///   ToolbarWindow (top) > SettingsWindow (when visible) > RegionFrameWindow (when visible) > OverlayWindow (bottom).
pub fn enforce_z_order(
    toolbar_hwnd: HWND,
    settings_hwnd: HWND,
    region_frame_hwnd: Option<HWND>,
    overlay_hwnd: HWND,
) {
    unsafe {
        if !overlay_hwnd.0.is_null() {
            let _ = SetWindowPos(
                overlay_hwnd,
                HWND_TOPMOST,
                0,
                0,
                0,
                0,
                SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE,
            );
        }
        if let Some(frame) = region_frame_hwnd {
            if !frame.0.is_null() && IsWindowVisible(frame).as_bool() {
                let _ = SetWindowPos(
                    frame,
                    HWND_TOPMOST,
                    0,
                    0,
                    0,
                    0,
                    SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE,
                );
            }
        }
        if !settings_hwnd.0.is_null() && IsWindowVisible(settings_hwnd).as_bool() {
            let _ = SetWindowPos(
                settings_hwnd,
                HWND_TOPMOST,
                0,
                0,
                0,
                0,
                SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE,
            );
        }
        if !toolbar_hwnd.0.is_null() {
            let _ = SetWindowPos(
                toolbar_hwnd,
                HWND_TOPMOST,
                0,
                0,
                0,
                0,
                SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE,
            );
        }
    }
}

/// Returns true if `pt` is within `hwnd`'s screen bounds (expanded by `margin_px`).
pub fn is_cursor_over_hwnd(hwnd: HWND, pt: POINT, margin_px: i32) -> bool {
    if hwnd.0.is_null() {
        return false;
    }
    unsafe {
        if !IsWindowVisible(hwnd).as_bool() {
            return false;
        }
        let mut rc = RECT::default();
        if GetWindowRect(hwnd, &mut rc).is_ok() {
            return pt.x >= rc.left - margin_px
                && pt.x <= rc.right + margin_px
                && pt.y >= rc.top - margin_px
                && pt.y <= rc.bottom + margin_px;
        }
    }
    false
}
