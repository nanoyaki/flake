{
  modules.nixos.home-assistant = _: {
    services.home-assistant.config."automation nix" = [
      # lighting
      {
        id = "1762864805870";
        alias = "Turn off light on sun rise";
        description = "Switch off bedroom lights at sunrise.";
        mode = "single";
        triggers = [
          {
            trigger = "sun";
            event = "sunrise";
            offset = 0;
          }
        ];
        actions = [
          {
            action = "light.turn_off";
            target.area_id = "bedroom";
          }
        ];
      }
      {
        id = "1762865049671";
        alias = "Turn off lights when away";
        description = "Switch off bedroom lights when leaving home.";
        mode = "single";
        triggers = [
          {
            trigger = "state";
            entity_id = [ "binary_sensor.hana_zuhause" ];
            from = "on";
            to = "off";
          }
        ];
        actions = [
          {
            action = "light.turn_off";
            target.area_id = "bedroom";
          }
        ];
      }
      {
        id = "1762870694762";
        alias = "Turn on mood lighting on sunset";
        description = "Warm lighting at sunset if home and not in bed.";
        mode = "single";
        triggers = [
          {
            trigger = "sun";
            event = "sunset";
            offset = 0;
          }
        ];
        conditions = [
          {
            condition = "state";
            entity_id = "input_boolean.bedtime";
            state = "off";
          }
          {
            condition = "state";
            entity_id = "binary_sensor.hana_zuhause";
            state = "on";
          }
        ];
        actions = [
          {
            action = "light.turn_on";
            target.entity_id = [
              "light.computer_lamp"
              "light.makeup_desk_lamp"
            ];
            data = {
              color_temp_kelvin = 2509;
              transition = 300;
            };
          }
        ];
      }
      {
        id = "1794440207936";
        alias = "Turn on lights when coming home";
        description = "Warm lights when arriving home after dark and not in bed.";
        mode = "single";
        triggers = [
          {
            trigger = "state";
            entity_id = [ "binary_sensor.hana_zuhause" ];
            from = "off";
            to = "on";
          }
        ];
        conditions = [
          {
            condition = "state";
            entity_id = "input_boolean.bedtime";
            state = "off";
          }
          {
            condition = "state";
            entity_id = "sun.sun";
            state = "below_horizon";
          }
        ];
        actions = [
          {
            action = "light.turn_on";
            target.entity_id = [
              "light.computer_lamp"
              "light.makeup_desk_lamp"
            ];
            data = {
              brightness_pct = 80;
              color_temp_kelvin = 2509;
              transition = 5;
            };
          }
        ];
      }
      {
        id = "1764867030208";
        alias = "Button controls";
        description = "1 single: computer lamp, 2 single: ceiling lamp, 3 single: makeup lamp, 2 double: toggle bedtime.";
        mode = "queued";
        max = 5;
        triggers = [
          {
            id = "b1_single";
            trigger = "device";
            domain = "mqtt";
            device_id = "1717814b0c2774e431ff733e42d4c6e8";
            type = "action";
            subtype = "1_single";
          }
          {
            id = "b2_single";
            trigger = "device";
            domain = "mqtt";
            device_id = "1717814b0c2774e431ff733e42d4c6e8";
            type = "action";
            subtype = "2_single";
          }
          {
            id = "b3_single";
            trigger = "device";
            domain = "mqtt";
            device_id = "1717814b0c2774e431ff733e42d4c6e8";
            type = "action";
            subtype = "3_single";
          }
          {
            id = "b2_double";
            trigger = "device";
            domain = "mqtt";
            device_id = "1717814b0c2774e431ff733e42d4c6e8";
            type = "action";
            subtype = "2_double";
          }
        ];
        actions = [
          {
            choose = [
              {
                conditions = [
                  {
                    id = "b1_single";
                    condition = "trigger";
                  }
                ];
                sequence = [
                  {
                    target.entity_id = "light.computer_lamp";
                    action = "light.toggle";
                  }
                ];
              }
              {
                conditions = [
                  {
                    id = "b2_single";
                    condition = "trigger";
                  }
                ];
                sequence = [
                  {
                    target.entity_id = "light.ceiling_lamp";
                    action = "light.toggle";
                    data = {
                      brightness_pct = 100;
                      transition = 1;
                    };
                  }
                ];
              }
              {
                conditions = [
                  {
                    id = "b3_single";
                    condition = "trigger";
                  }
                ];
                sequence = [
                  {
                    target.entity_id = "light.makeup_desk_lamp";
                    action = "light.toggle";
                    data.transition = 1;
                  }
                ];
              }
              {
                conditions = [
                  {
                    id = "b2_double";
                    condition = "trigger";
                  }
                ];
                sequence = [
                  {
                    target.entity_id = "input_boolean.bedtime";
                    action = "input_boolean.toggle";
                  }
                ];
              }
            ];
          }
        ];
      }

      # bedtime
      {
        id = "1764368732515";
        alias = "Bedtime tag toggle";
        description = "Toggle bedtime mode by scanning the NFC tag.";
        mode = "single";
        triggers = [
          {
            trigger = "tag";
            tag_id = "5b586abd-0288-4b9d-97e4-f4839fa1764f";
          }
        ];
        actions = [
          {
            action = "input_boolean.toggle";
            target.entity_id = "input_boolean.bedtime";
          }
        ];
      }

      {
        id = "1763682344951";
        alias = "Send bedtime notification";
        description = "Remind me to go to bed 8 hours before my next alarm.";
        mode = "single";
        triggers = [
          {
            alias = "8 hours before alarm";
            trigger = "template";
            value_template = ''
              {% set alarm = states('sensor.hana_next_alarm_2') %}
              {{ alarm not in ['unknown', 'unavailable', 'none', ''']
                 and (as_timestamp(alarm) - 28800) <= as_timestamp(now())
                 and (as_timestamp(alarm) - 28800) > as_timestamp(now()) - 60 }}
            '';
          }
        ];
        conditions = [
          {
            alias = "Home";
            entity_id = "binary_sensor.hana_zuhause";
            condition = "state";
            state = "on";
          }
          {
            alias = "Not already in bed";
            entity_id = "input_boolean.bedtime";
            condition = "state";
            state = "off";
          }
        ];
        actions = [
          {
            alias = "Send bedtime reminder";
            action = "script.bedtime_notification";
          }
        ];
      }

      {
        id = "1764185149148";
        alias = "Turn off devices when going to sleep";
        description = "Switch off bedroom lights when bedtime starts.";
        mode = "single";
        triggers = [
          {
            entity_id = [ "input_boolean.bedtime" ];
            trigger = "state";
            from = "off";
            to = "on";
          }
        ];
        actions = [
          {
            target.area_id = "bedroom";
            action = "light.turn_off";
          }
        ];
      }

      # heating
      {
        id = "1763668390688";
        alias = "Heater controller";
        description = "Heat when i'm home and awake (or keep warm is on), the room is not too warm and the balcony door is closed. Otherwise turn the thermostat off.";
        mode = "restart";
        triggers = [
          {
            alias = "Presence, bedtime, keep warm or balcony door changed";
            entity_id = [
              "input_boolean.bedtime"
              "input_boolean.keep_warm"
              "binary_sensor.hana_zuhause"
              "binary_sensor.balcony_contact_contact"
            ];
            trigger = "state";
            not_from = [
              "unavailable"
              "unknown"
            ];
            not_to = [
              "unavailable"
              "unknown"
            ];
          }
          {
            alias = "Room temperature state held for 30 seconds";
            entity_id = [ "binary_sensor.bedroom_heat" ];
            trigger = "state";
            not_from = [
              "unavailable"
              "unknown"
            ];
            not_to = [
              "unavailable"
              "unknown"
            ];
            for = "00:00:10";
          }
        ];
        conditions = [
          {
            alias = "Room sensor and balcony sensor are available";
            condition = "template";
            value_template = ''
              {{ states('binary_sensor.bedroom_heat') not in ['unavailable', 'unknown']
                 and states('binary_sensor.balcony_contact_contact') not in ['unavailable', 'unknown'] }}
            '';
          }
        ];
        actions = [
          {
            alias = "Work out whether the heater should be on";
            variables = {
              home = "{{ is_state('binary_sensor.hana_zuhause', 'on') }}";
              awake = "{{ is_state('input_boolean.bedtime', 'off') }}";
              keep_warm = "{{ is_state('input_boolean.keep_warm', 'on') }}";
              too_warm = "{{ is_state('binary_sensor.bedroom_heat', 'on') }}";
              balcony_open = "{{ is_state('binary_sensor.balcony_contact_contact', 'on') }}";
              want_heat = "{{ not too_warm and not balcony_open and ((home and awake) or keep_warm) }}";
            };
          }
          {
            alias = "Apply the result to the thermostat";
            choose = [
              {
                alias = "Heater should be heating but is off";
                conditions = [
                  {
                    alias = "Want heat and thermostat is off";
                    condition = "template";
                    value_template = "{{ want_heat and is_state('climate.bedroom_thermostat', 'off') }}";
                  }
                ];
                sequence = [
                  {
                    alias = "Turn thermostat to heat";
                    target.entity_id = "climate.bedroom_thermostat";
                    action = "climate.set_hvac_mode";
                    data.hvac_mode = "heat";
                  }
                ];
              }
              {
                alias = "Heater should be off but is heating";
                conditions = [
                  {
                    alias = "Don't want heat and thermostat is heating";
                    condition = "template";
                    value_template = "{{ not want_heat and is_state('climate.bedroom_thermostat', 'heat') }}";
                  }
                ];
                sequence = [
                  {
                    alias = "Turn thermostat off";
                    target.entity_id = "climate.bedroom_thermostat";
                    action = "climate.set_hvac_mode";
                    data.hvac_mode = "off";
                  }
                ];
              }
            ];
          }
        ];
      }

      {
        id = "1795011688985";
        alias = "Heater target debounce fix";
        description = "Keeps the thermostat setpoint equal to the heater target";
        mode = "restart";
        triggers = [
          {
            alias = "Helper changed";
            entity_id = [ "climate.bedroom_thermostat" ];
            trigger = "state";
            not_from = [
              "unavailable"
              "unknown"
            ];
            not_to = [
              "unavailable"
              "unknown"
            ];
          }
          {
            alias = "Thermostat target temperature debounced";
            entity_id = "climate.thermostat";
            attribute = "temperature";
            trigger = "state";
            for = "00:00:01";
          }
          {
            alias = "Thermostat changed state";
            entity_id = "climate.thermostat";
            trigger = "state";
            not_from = [
              "unavailable"
              "unknown"
            ];
            not_to = [
              "unavailable"
              "unknown"
            ];
          }
          {
            alias = "Thermostat action changed";
            trigger = "state";
            entity_id = "climate.thermostat";
            attribute = "hvac_action";
          }
        ];
        conditions = [
          {
            alias = "Both entities usable";
            condition = "template";
            value_template = ''
              {{ state_attr('climate.bedroom_thermostat', 'temperature') is number
                 and state_attr('climate.thermostat', 'temperature') is number }}
            '';
          }
          {
            alias = "Setpoint actually differs";
            condition = "template";
            value_template = ''
              {{ (state_attr('climate.thermostat', 'temperature') | float
                  - state_attr('climate.bedroom_thermostat', 'temperature') | float) | abs > 0.1 }}
            '';
          }
        ];
        actions = [
          {
            alias = "Apply helper value";
            target.entity_id = "climate.thermostat";
            action = "climate.set_temperature";
            data.temperature = "{{ state_attr('climate.bedroom_thermostat', 'temperature') | float }}";
          }
        ];
      }

      {
        id = "1794457518616";
        alias = "Ventilation reminder";
        description = "Notify when bedroom humidity stays too high and remind myself to ventilate.";
        mode = "single";
        triggers = [
          {
            alias = "Humidity above 65% for 10 minutes";
            entity_id = [ "sensor.max_humidity" ];
            trigger = "numeric_state";
            above = 65;
            for = "00:10:00";
          }
          {
            alias = "Balcony door opened";
            entity_id = "binary_sensor.balcony_contact_contact";
            trigger = "state";
            from = "off";
            to = "on";
          }
        ];
        conditions = [
          {
            alias = "Home";
            entity_id = "binary_sensor.hana_zuhause";
            condition = "state";
            state = "on";
          }
          {
            alias = "Not in bedtime mode";
            entity_id = "input_boolean.bedtime";
            condition = "state";
            state = "off";
          }
          {
            alias = "Humidity is still high";
            entity_id = "sensor.max_humidity";
            condition = "numeric_state";
            above = 65;
          }
          {
            alias = "Balcony door is closed";
            entity_id = "binary_sensor.balcony_contact_contact";
            condition = "state";
            state = "off";
          }
        ];
        actions = [
          {
            alias = "Send ventilation reminder";
            action = "notify.mobile_app_hana";
            data = {
              title = "Bedroom ventilation";
              message = "Bedroom humidity is {{ states('sensor.thermo_hygrometer_humidity') }}%. Consider opening the balcony door for fresh air.";
            };
          }
        ];
      }

      # alerts
      {
        id = "1794452097376";
        alias = "Zigbee2MQTT offline alert";
        description = "Notify if the Zigbee bridge is down.";
        mode = "single";
        triggers = [
          {
            alias = "Bridge offline for 5 minutes";
            entity_id = "binary_sensor.zigbee2mqtt_bridge_connection_state";
            trigger = "state";
            to = "off";
            for = "00:05:00";
          }
        ];
        actions = [
          {
            alias = "Notify";
            action = "notify.mobile_app_hana";
            data = {
              title = "Zigbee";
              message = "The Zigbee2MQTT bridge is offline.";
            };
          }
        ];
      }

      {
        id = "1794452132145";
        alias = "Fridge power alert";
        description = "Notify if the fridge socket is off or unreachable.";
        mode = "single";
        triggers = [
          {
            alias = "Fridge socket off or unavailable for 10 minutes";
            entity_id = "switch.fridge";
            trigger = "state";
            to = [
              "off"
              "unavailable"
            ];
            for = "00:10:00";
          }
        ];
        actions = [
          {
            alias = "Notify";
            action = "notify.mobile_app_hana";
            data = {
              title = "Fridge";
              message = "The fridge socket is {{ states('switch.fridge') }}.";
            };
          }
        ];
      }

      {
        id = "1794452160020";
        alias = "Low battery alert";
        description = "Notify when a Zigbee device battery runs low.";
        mode = "queued";
        max = 10;
        triggers = [
          {
            alias = "Battery level below 20%";
            entity_id = [
              "sensor.balcony_contact_battery"
              "sensor.motion_sensor_battery"
              "sensor.bedroom_switch_battery"
              "sensor.thermo_hygrometer_battery"
              "sensor.new_thermo_hygrometer_battery"
            ];
            trigger = "numeric_state";
            below = 20;
          }
          {
            alias = "Battery reported low";
            entity_id = [
              "binary_sensor.thermostat_battery_low"
              "binary_sensor.balcony_contact_battery_low"
            ];
            trigger = "state";
            to = "on";
          }
        ];
        actions = [
          {
            alias = "Notify which device needs a battery";
            action = "notify.mobile_app_hana";
            data = {
              title = "Low battery";
              message = "{{ trigger.to_state.name }} needs a new battery.";
            };
          }
        ];
      }
    ];
  };
}
