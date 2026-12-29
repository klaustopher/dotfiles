-- HDMI/DP audio slots are assigned to monitors dynamically, so the profile
-- WirePlumber stored on the last boot may point to a different monitor now.

cutils = require ("common-utils")
log = Log.open_topic ("s-device")

-- Run bin/audio-monitors to list the available monitor names
MONITOR_NAME ="Odyssey G85SB"

function findMonitorRoute (device)
  for p in device:iterate_params ("EnumRoute") do
    local route = cutils.parseParam (p, "EnumRoute")
    if route and route.available == "yes" then
      for _, value in ipairs (route.info) do
        if value == MONITOR_NAME then
          return route
        end
      end
    end
  end
end

SimpleEventHook {
  name = "device/find-samsung-profile",
  before = "device/find-stored-profile",
  interests = {
    EventInterest {
      Constraint { "event.type", "=", "select-profile" },
    },
  },
  execute = function (event)
    local device = event:get_subject ()
    local route = findMonitorRoute (device)
    if not route then
      return
    end

    local stereo_profile_index = route.profiles[1]
    for p in device:iterate_params ("EnumProfile") do
      local profile = cutils.parseParam (p, "EnumProfile")
      if profile and profile.index == stereo_profile_index then
        log:info (device, "Found profile " .. profile.name .. " for " .. MONITOR_NAME)
        event:set_data ("selected-profile", profile)
        return
      end
    end
  end
}:register ()

SimpleEventHook {
  name = "device/select-profile-on-monitor-changed",
  interests = {
    EventInterest {
      Constraint { "event.type", "=", "device-params-changed" },
      Constraint { "event.subject.param-id", "=", "EnumRoute" },
    },
  },
  execute = function (event)
    local device = event:get_subject ()
    if findMonitorRoute (device) then
      event:get_source ():call ("push-event", "select-profile", device, nil)
    end
  end
}:register ()
