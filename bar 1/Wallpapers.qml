pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    
    property string wallpaperDir: "/home/lavander/Documents/Wallpapers"
    property var wallpapers: []
    property string currentWallpaper: ""
    
    Component.onCompleted: findWallpapers.running = true
    
    // Find all wallpapers in directory
    Process {
        id: findWallpapers
        command: [
            "bash", "-c",
            "find " + root.wallpaperDir +
            " -maxdepth 1 -type f \\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o -iname '*.gif' \\) | sort"
        ]
        
        stdout: StdioCollector {
            onStreamFinished: {
                var list = text.trim().split("\n").filter(p => p.length > 0)
                root.wallpapers = list
            }
        }
    }
    
    // Main function to set wallpaper
    function setWallpaper(path) {
        if (!path) return
        
        currentWallpaper = path
        
        // Step 1: Set wallpaper with swww
        swww.command = ["swww", "img", path, "--transition-type", "fade"]
        swww.running = true
        
        // Step 2: Generate colors with wal
        wal.command = ["wal", "-i", path, "-n"]
        wal.running = true
    }
    
    // Random wallpaper function
    function randomWallpaper() {
        if (wallpapers.length === 0) return
        
        var randomIndex = Math.floor(Math.random() * wallpapers.length)
        setWallpaper(wallpapers[randomIndex])
    }
    
    // Get filename from path
    function getFilename(path) {
        return path.split("/").pop()
    }
    
    // Process: swww (set wallpaper)
    Process { 
        id: swww 
        
        onExited: {
            if (exitCode === 0) {
                console.log("Wallpaper set successfully:", currentWallpaper)
            } else {
                console.error("Failed to set wallpaper. Exit code:", exitCode)
            }
        }
    }
    
    // Process: wal (generate colors)
    Process {
        id: wal
        
        onExited: {
            if (exitCode === 0) {
                console.log("Colors generated successfully")
                // Wait a bit for wal to finish writing files, then run post-processing
                postProcessTimer.start()
            } else {
                console.error("Failed to generate colors. Exit code:", exitCode)
            }
        }
    }
    
    // Timer to delay post-processing until wal files are written
    Timer {
        id: postProcessTimer
        interval: 500
        onTriggered: {
            // Run the post-processing script
            postProcess.running = true
        }
    }
    
    // Process: Post-processing (update configs and restart services)
    Process {
        id: postProcess
        command: ["bash", "-c", generatePostProcessScript()]
        
        onExited: {
            if (exitCode === 0) {
                console.log("Post-processing completed successfully")
                // Reload pywal colors in QML
                reloadTimer.start()
            } else {
                console.error("Post-processing failed. Exit code:", exitCode)
            }
        }
        
        stdout: StdioCollector {
            onStreamFinished: {
                if (text.length > 0) {
                    console.log("Post-process output:", text)
                }
            }
        }
        
        stderr: StdioCollector {
            onStreamFinished: {
                if (text.length > 0) {
                    console.error("Post-process errors:", text)
                }
            }
        }
    }
    
    // Generate the post-processing bash script
    function generatePostProcessScript() {
        var script = `
# 2. Generate the CSS file that Waybar can actually use
cat > $HOME/.config/rofi/type-7/style-2.rasi<<EOF
/**
 *
 * Author : Aditya Shakya (adi1090x)
 * Github : @adi1090x
 * 
 * Rofi Theme File
 * Rofi Version: 1.7.3
 **/

@import "$HOME/.cache/wal/colors-rofi-dark.rasi"

/*****----- Configuration -----*****/
configuration {
	modi:                       "drun,run,filebrowser,window";
    show-icons:                 true;
    display-drun:               "APPS";
    display-run:                "RUN";
    display-filebrowser:        "FILES";
    display-window:             "WINDOW";
	drun-display-format:        "{name}";
	window-format:              "{w} · {c} · {t}";
}

/*****----- Global Properties -----*****/
* {
    font:                        "JetBrains Mono Nerd Font 10";
    background-alt:              @selected-normal-background;
    active:                      #00CCF5;
    urgent:                      #8D0083;
}

/*****----- Main Window -----*****/
window {
    /* properties for window widget */
    transparency:                "real";
    location:                    center;
    anchor:                      center;
    fullscreen:                  false;
    width:                       1000px;
    x-offset:                    0px;
    y-offset:                    0px;

    /* properties for all widgets */
    enabled:                     true;
    border-radius:               15px;
    cursor:                      "default";
    background-color:            @normal-background;
}

/*****----- Main Box -----*****/
mainbox {
    enabled:                     true;
    spacing:                     0px;
    background-color:            transparent;
    orientation:                 horizontal;
    children:                    [ "imagebox", "listbox" ];
}

imagebox {
    padding:                     20px;
    background-color:            transparent;
    background-image:            url("${currentWallpaper}", height);
    orientation:                 vertical;
    children:                    [ "inputbar", "dummy", "mode-switcher" ];
}

listbox {
    spacing:                     20px;
    padding:                     20px;
    background-color:            transparent;
    orientation:                 vertical;
    children:                    [ "message", "listview" ];
}

dummy {
    background-color:            transparent;
}

/*****----- Inputbar -----*****/
inputbar {
    enabled:                     true;
    spacing:                     10px;
    padding:                     15px;
    border-radius:               10px;
    background-color:            @background-alt;
    text-color:                  @active-foreground;
    children:                    [ "textbox-prompt-colon", "entry" ];
}
textbox-prompt-colon {
    enabled:                     true;
    expand:                      false;
    str:                         "";
    background-color:            inherit;
    text-color:                  inherit;
}
entry {
    enabled:                     true;
    background-color:            inherit;
    text-color:                  inherit;
    cursor:                      text;
    placeholder:                 "Search";
    placeholder-color:           inherit;
}

/*****----- Mode Switcher -----*****/
mode-switcher{
    enabled:                     true;
    spacing:                     20px;
    background-color:            transparent;
    text-color:                  @active-foreground;
}
button {
    padding:                     15px;
    border-radius:               10px;
    background-color:            @background-alt;
    text-color:                  inherit;
    cursor:                      pointer;
}
button selected {
    background-color:            @selected-active-background;
    text-color:                  @active-foreground;
}

/*****----- Listview -----*****/
listview {
    enabled:                     true;
    columns:                     1;
    lines:                       8;
    cycle:                       true;
    dynamic:                     true;
    scrollbar:                   false;
    layout:                      vertical;
    reverse:                     false;
    fixed-height:                true;
    fixed-columns:               true;
    
    spacing:                     10px;
    background-color:            transparent;
    text-color:                  @active-foreground;
    cursor:                      "default";
}

/*****----- Elements -----*****/
element {
    enabled:                     true;
    spacing:                     15px;
    padding:                     8px;
    border-radius:               10px;
    background-color:            transparent;
    text-color:                  @active-foreground;
    cursor:                      pointer;
}
element normal.normal {
    background-color:            inherit;
    text-color:                  inherit;
}
element normal.urgent {
    background-color:            @urgent;
    text-color:                  @active-foreground;
}
element normal.active {
    background-color:            @active;
    text-color:                  @active-foreground;
}
element selected.normal {
    background-color:            @selected-active-background;
    text-color:                  @active-foreground;
}
element selected.urgent {
    background-color:            @urgent;
    text-color:                  @active-foreground;
}
element selected.active {
    background-color:            @urgent;
    text-color:                  @active-foreground;
}
element-icon {
    background-color:            transparent;
    text-color:                  inherit;
    size:                        32px;
    cursor:                      inherit;
}
element-text {
    background-color:            transparent;
    text-color:                  inherit;
    cursor:                      inherit;
    vertical-align:              0.5;
    horizontal-align:            0.0;
}

/*****----- Message -----*****/
message {
    background-color:            transparent;
}
textbox {
    padding:                     15px;
    border-radius:               10px;
    background-color:            @background-alt;
    text-color:                  @active-foreground;
    vertical-align:              0.5;
    horizontal-align:            0.0;
}
error-message {
    padding:                     15px;
    border-radius:               20px;
    background-color:            @normal-background;
    text-color:                  @active-foreground;
}
EOF

cat > $HOME/.config/hypr/hyprlock.conf<<EOF

background {
    path = ${currentWallpaper}
    blur_passes = 1
}


source = $HOME/.cache/wal/colors-hyprland.conf

label {
    text = cmd[update:1000] echo "$(date)"
    color = $color1 
    font_size = 25
    font_family = Noto Sans

    position = 0, 80
    halign = center
    valign = center
}

shape {
    size = 900, 60
    color = $foreground
    rounding = -1 # circle
    border_size = 4
    border_color = $foreground

    position = 0, 80
    halign = center
    valign = center
}
input-field {
    size = 20%, 5%
    outline_thickness = 3
    inner_color = rgba(255, 255, 255, 0) # no fill

    outer_color = $color2 $color4 45deg
    check_color= $color1 $color6 120deg
    fail_color= $color6 $color10 40deg

    font_color = $foreground
    fade_on_empty = false
    rounding = 15

    position = 0, -20
    halign = center
    valign = center
}
EOF

cat > $HOME/.config/rofi/type-7/simple2.rasi<<EOF
/**
 *
 * Author : Aditya Shakya (adi1090x)
 * Github : @adi1090x
 * 
 * Rofi Theme File
 * Rofi Version: 1.7.3
 **/

@import "$HOME/.cache/wal/colors-rofi-dark.rasi"

/*****----- Global Properties -----*****/
* {
    font:                        "JetBrains Mono Nerd Font 10";
    background-alt:              @selected-normal-background;
    active:                      #024604ff;
    urgent:                      #7c000eff;
}

/*****----- Main Window -----*****/
window {
    /* properties for window widget */
    transparency:                "real";
    location:                    center;
    anchor:                      center;
    fullscreen:                  false;
    width:                       1000px;
    x-offset:                    0px;
    y-offset:                    0px;

    /* properties for all widgets */
    enabled:                     true;
    border-radius:               15px;
    cursor:                      "default";
    background-color:            @normal-background;
}

/*****----- Main Box -----*****/
mainbox {
    enabled:                     true;
    spacing:                     0px;
    background-color:            transparent;
    orientation:                 horizontal;
    children:                    [ "imagebox", "listbox" ];
}

imagebox {
    padding:                     20px;
    background-color:            transparent;
    background-image:            url("${currentWallpaper}", height);
    orientation:                 vertical;
    children:                    [ "inputbar", "dummy", "mode-switcher" ];
}

listbox {
    spacing:                     20px;
    padding:                     20px;
    background-color:            transparent;
    orientation:                 vertical;
    children:                    [ "message", "listview" ];
}

dummy {
    background-color:            transparent;
}

/*****----- Inputbar -----*****/
inputbar {
    enabled:                     true;
    spacing:                     10px;
    padding:                     15px;
    border-radius:               10px;
    background-color:            @background-alt;
    text-color:                  @active-foreground;
    children:                    [ "textbox-prompt-colon", "entry" ];
}
textbox-prompt-colon {
    enabled:                     true;
    expand:                      false;
    str:                         "";
    background-color:            inherit;
    text-color:                  inherit;
}
entry {
    enabled:                     true;
    background-color:            inherit;
    text-color:                  inherit;
    cursor:                      text;
    placeholder:                 "Search";
    placeholder-color:           inherit;
}

/*****----- Mode Switcher -----*****/
mode-switcher{
    enabled:                     true;
    spacing:                     20px;
    background-color:            transparent;
    text-color:                  @active-foreground;
}
button {
    padding:                     15px;
    border-radius:               10px;
    background-color:            @background-alt;
    text-color:                  inherit;
    cursor:                      pointer;
}
button selected {
    background-color:            @selected-active-background;
    text-color:                  @active-foreground;
}

/*****----- Listview -----*****/
listview {
    enabled:                     true;
    columns:                     1;
    lines:                       8;
    cycle:                       true;
    dynamic:                     true;
    scrollbar:                   false;
    layout:                      vertical;
    reverse:                     false;
    fixed-height:                true;
    fixed-columns:               true;
    
    spacing:                     10px;
    background-color:            transparent;
    text-color:                  @active-foreground;
    cursor:                      "default";
}

/*****----- Elements -----*****/
element {
    enabled:                     true;
    spacing:                     15px;
    padding:                     8px;
    border-radius:               10px;
    background-color:            transparent;
    text-color:                  @active-foreground;
    cursor:                      pointer;
}
element normal.normal {
    background-color:            inherit;
    text-color:                  inherit;
}
element normal.urgent {
    background-color:            @urgent;
    text-color:                  @active-foreground;
}
element normal.active {
    background-color:            @active;
    text-color:                  @active-foreground;
}
element selected.normal {
    background-color:            @selected-active-background;
    text-color:                  @active-foreground;
}
element selected.urgent {
    background-color:            @urgent;
    text-color:                  @active-foreground;
}
element selected.active {
    background-color:            @urgent;
    text-color:                  @active-foreground;
}
element-icon {
    background-color:            transparent;
    text-color:                  inherit;
    size:                        32px;
    cursor:                      inherit;
}
element-text {
    background-color:            transparent;
    text-color:                  inherit;
    cursor:                      inherit;
    vertical-align:              0.5;
    horizontal-align:            0.0;
}

/*****----- Message -----*****/
message {
    background-color:            transparent;
}
textbox {
    padding:                     15px;
    border-radius:               10px;
    background-color:            @background-alt;
    text-color:                  @active-foreground;
    vertical-align:              0.5;
    horizontal-align:            0.0;
}
error-message {
    padding:                     15px;
    border-radius:               20px;
    background-color:            @normal-background;
    text-color:                  @active-foreground;
}


EOF

cat > $HOME/.config/rofi/type-7/simple.rasi<<EOF
/**
 *
 * Author : Aditya Shakya (adi1090x)
 * Github : @adi1090x
 * 
 * Rofi Theme File
 * Rofi Version: 1.7.3
 **/

@import "$HOME/.cache/wal/colors-rofi-dark.rasi"

/*****----- Global Properties -----*****/
* {
    font:                        "JetBrains Mono Nerd Font 10";
    background-alt:              @selected-normal-background;
    active:                      #024604ff;
    urgent:                      #7c000eff;
}

/*****----- Main Window -----*****/
window {
    /* properties for window widget */
    transparency:                "real";
    location:                    center;
    anchor:                      center;
    fullscreen:                  false;
    width:                       1000px;
    x-offset:                    0px;
    y-offset:                    0px;

    /* properties for all widgets */
    enabled:                     true;
    border-radius:               15px;
    cursor:                      "default";
    background-color:            @normal-background;
}

/*****----- Main Box -----*****/
mainbox {
    enabled:                     true;
    spacing:                     0px;
    background-color:            transparent;
    orientation:                 horizontal;
    children:                    [ "imagebox", "listbox" ];
}

imagebox {
    padding:                     20px;
    background-color:            transparent;
    background-image:            url("${currentWallpaper}", height);
    orientation:                 vertical;
    children:                    [ "inputbar", "dummy", "mode-switcher" ];
}

listbox {
    spacing:                     20px;
    padding:                     20px;
    background-color:            transparent;
    orientation:                 vertical;
    children:                    [ "message", "listview" ];
}

dummy {
    background-color:            transparent;
}

/*****----- Inputbar -----*****/
inputbar {
    enabled:                     false;
    spacing:                     10px;
    padding:                     15px;
    border-radius:               10px;
    background-color:            @background-alt;
    text-color:                  @active-foreground;
    children:                    [ "textbox-prompt-colon", "entry" ];
}
textbox-prompt-colon {
    enabled:                     true;
    expand:                      false;
    str:                         "";
    background-color:            inherit;
    text-color:                  inherit;
}
entry {
    enabled:                     true;
    background-color:            inherit;
    text-color:                  inherit;
    cursor:                      text;
    placeholder:                 "Search";
    placeholder-color:           inherit;
}

/*****----- Mode Switcher -----*****/
mode-switcher{
    enabled:                     true;
    spacing:                     20px;
    background-color:            transparent;
    text-color:                  @active-foreground;
}
button {
    padding:                     15px;
    border-radius:               10px;
    background-color:            @background-alt;
    text-color:                  inherit;
    cursor:                      pointer;
}
button selected {
    background-color:            @selected-active-background;
    text-color:                  @active-foreground;
}

/*****----- Listview -----*****/
listview {
    enabled:                     true;
    columns:                     1;
    lines:                       8;
    cycle:                       true;
    dynamic:                     true;
    scrollbar:                   false;
    layout:                      vertical;
    reverse:                     false;
    fixed-height:                true;
    fixed-columns:               true;
    
    spacing:                     10px;
    background-color:            transparent;
    text-color:                  @active-foreground;
    cursor:                      "default";
}

/*****----- Elements -----*****/
element {
    enabled:                     true;
    spacing:                     15px;
    padding:                     8px;
    border-radius:               10px;
    background-color:            transparent;
    text-color:                  @active-foreground;
    cursor:                      pointer;
}
element normal.normal {
    background-color:            inherit;
    text-color:                  inherit;
}
element normal.urgent {
    background-color:            @urgent;
    text-color:                  @active-foreground;
}
element normal.active {
    background-color:            @active;
    text-color:                  @active-foreground;
}
element selected.normal {
    background-color:            @selected-active-background;
    text-color:                  @active-foreground;
}
element selected.urgent {
    background-color:            @urgent;
    text-color:                  @active-foreground;
}
element selected.active {
    background-color:            @urgent;
    text-color:                  @active-foreground;
}
element-icon {
    background-color:            transparent;
    text-color:                  inherit;
    size:                        32px;
    cursor:                      inherit;
}
element-text {
    background-color:            transparent;
    text-color:                  inherit;
    cursor:                      inherit;
    vertical-align:              0.5;
    horizontal-align:            0.0;
}

/*****----- Message -----*****/
message {
    background-color:            transparent;
}
textbox {
    padding:                     15px;
    border-radius:               10px;
    background-color:            @background-alt;
    text-color:                  @active-foreground;
    vertical-align:              0.5;
    horizontal-align:            0.0;
}
error-message {
    padding:                     15px;
    border-radius:               20px;
    background-color:            @normal-background;
    text-color:                  @active-foreground;
}
EOF

# Copy color files to config directories
cp -f $HOME/.cache/wal/colors-waybar.css $HOME/.config/waybar/ 2>/dev/null || true
cp -f $HOME/.cache/wal/gtk-colors.css $HOME/.config/gtk-4.0/ 2>/dev/null || true
cp -f $HOME/.cache/wal/gtk-colors.css $HOME/.config/gtk-3.0/ 2>/dev/null || true
cp -f $HOME/.cache/wal/midnight-discord.css $HOME/.config/vesktop/themes/midnight-discord.css 2>/dev/null || true
rm -f "$HOME/.config/quickshell/bar 1/PywalColors.qml"
cp "$HOME/.cache/wal/PywalColors.qml" "$HOME/.config/quickshell/bar 1/PywalColors.qml"


# Restart services to apply new colors
pkill vesktop 2>/dev/null || true
sleep 0.1
pkill swayosd-server 2>/dev/null || true
sleep 0.1
swayosd-server & disown
pkill dunst 2>/dev/null && dunst -config $HOME/.cache/wal/dunstrc & disown
pkill waybar 2>/dev/null
waybar & disown

# Send notification
notify-send "Wallpaper Changed" "Colors updated successfully!" -i ${currentWallpaper}
`;
        
        return script;
    }
    
    // Timer to reload PywalColors after everything is done
    Timer {
        id: reloadTimer
        interval: 500
        onTriggered: PywalColors.reload()
    }
}