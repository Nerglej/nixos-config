let
  dp-1 = {
    width = 3840;
    height = 2160;
    scale = 1.3333;
  };
  dp-2 = {
    width = 1920;
    height = 1080;
    scale = 1.0;
  };
in
[
  {
    name = "DP-1";
    width = dp-1.width;
    height = dp-1.height;
    refresh = 144.0;
    x = dp-2.width / dp-2.scale;
    y = dp-2.height / dp-2.scale / 2 - dp-1.height / 2;
    scale = dp-1.scale;
  }
  {
    name = "DP-2";
    width = dp-2.width;
    height = dp-2.height;
    refresh = 240.0;
    x = 0.0;
    y = 0.0;
    scale = dp-2.scale;
  }
]
