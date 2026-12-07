--[[
OBS Studio script: automatically choose the best microphone.

Uses the headset microphone (e.g. Arctis Nova Pro Wireless) when its device is
connected; otherwise falls back to the laptop's built-in microphone. Both
microphones are monitored to a virtual audio device (e.g. BlackHole 2ch), so
apps such as Zoom and Loom only need "BlackHole 2ch" selected as their mic.

Setup:
  1. In OBS, create two "Audio Input Capture" sources:
       - "Headset mic" -> the Arctis microphone (with Gain/Limiter filters)
       - "Laptop mic"  -> "MacBook Pro Microphone" (not "Default")
  2. Edit -> Advanced Audio Properties: tick Audio Monitoring "Enable" for both.
  3. Settings -> Audio -> Advanced -> Monitoring Device: "BlackHole 2ch".
  4. Tools -> Scripts -> "+" -> select this file, and check the settings match
     your source names and headset device name.

Every few seconds the script checks whether a microphone whose name contains
the configured text is present, and mutes whichever source isn't needed.
Results are logged in Tools -> Scripts -> Script Log.

Note: this detects the headset's base station/USB device, not whether the
headset itself is powered on.
]]

obs = obslua

local CHECK_INTERVAL_MS = 3000

local cfg = {
  device_match = "Arctis",
  headset_source = "Headset mic",
  fallback_source = "Laptop mic",
}

local last_state = nil

local function headset_present()
  local props = obs.obs_get_source_properties("coreaudio_input_capture")
  if props == nil then
    return false
  end

  local found = false
  local device_list = obs.obs_properties_get(props, "device_id")
  local match = string.lower(cfg.device_match)

  if device_list ~= nil and match ~= "" then
    local count = obs.obs_property_list_item_count(device_list)
    for i = 0, count - 1 do
      local name = obs.obs_property_list_item_name(device_list, i)
      if name and string.find(string.lower(name), match, 1, true) then
        found = true
        break
      end
    end
  end

  obs.obs_properties_destroy(props)
  return found
end

local function set_active(source_name, active)
  local source = obs.obs_get_source_by_name(source_name)
  if source == nil then
    obs.script_log(obs.LOG_WARNING, "Source not found: " .. source_name)
    return false
  end

  obs.obs_source_set_muted(source, not active)
  obs.obs_source_release(source)
  return true
end

local function check_microphones()
  local use_headset = headset_present()
  if use_headset == last_state then
    return
  end

  local headset_ok = set_active(cfg.headset_source, use_headset)
  local fallback_ok = set_active(cfg.fallback_source, not use_headset)

  -- Retry on the next check if OBS has not finished loading sources yet.
  if headset_ok and fallback_ok then
    last_state = use_headset
    obs.script_log(
      obs.LOG_INFO,
      use_headset and "Using headset microphone" or "Using laptop microphone"
    )
  end
end

function script_description()
  return "Uses the headset microphone when connected; otherwise uses the laptop microphone."
end

function script_properties()
  local props = obs.obs_properties_create()
  obs.obs_properties_add_text(props, "device_match", "Headset device name contains", obs.OBS_TEXT_DEFAULT)
  obs.obs_properties_add_text(props, "headset_source", "Headset OBS source", obs.OBS_TEXT_DEFAULT)
  obs.obs_properties_add_text(props, "fallback_source", "Laptop OBS source", obs.OBS_TEXT_DEFAULT)
  return props
end

function script_defaults(settings)
  obs.obs_data_set_default_string(settings, "device_match", "Arctis")
  obs.obs_data_set_default_string(settings, "headset_source", "Headset mic")
  obs.obs_data_set_default_string(settings, "fallback_source", "Laptop mic")
end

function script_update(settings)
  cfg.device_match = obs.obs_data_get_string(settings, "device_match")
  cfg.headset_source = obs.obs_data_get_string(settings, "headset_source")
  cfg.fallback_source = obs.obs_data_get_string(settings, "fallback_source")
  last_state = nil
end

function script_load(settings)
  obs.timer_add(check_microphones, CHECK_INTERVAL_MS)
end

function script_unload()
  obs.timer_remove(check_microphones)
end
