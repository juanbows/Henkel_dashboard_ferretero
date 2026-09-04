-- Georreferenciacion completa con la Geocoding API de Google
-- (supabase/etl/geocodificar_todo.py). Reemplaza las coordenadas del
-- maestro de PDV, que tenian puntos en Antioquia y Norte de Santander
-- para tiendas de Soacha.
--
-- Cada punto pasa cuatro filtros: direccion reconstruida bien, calidad
-- de Google aceptable, conserva el SUR/ESTE de la direccion original, y
-- cae a menos de 45 km de la mediana de su ruta.
-- 2576 resueltos, 303 sin resolver.

-- 1: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0938476, 4.6095099), 4326) where cliente_id = 1;
-- 2: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0885284, 4.607047), 4326) where cliente_id = 2;
-- 3: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0890307, 4.6075575), 4326) where cliente_id = 3;
-- 4: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08847209999999, 4.6049061), 4326) where cliente_id = 4;
-- 5: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08909969999999, 4.6073832), 4326) where cliente_id = 5;
-- 6: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.06298679999999, 4.6477111), 4326) where cliente_id = 6;
-- 7: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0882316, 4.6068672), 4326) where cliente_id = 7;
-- 8: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0886003, 4.607142899999999), 4326) where cliente_id = 8;
-- 9: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.079803, 4.601412), 4326) where cliente_id = 9;
-- 10: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08809269999999, 4.6064509), 4326) where cliente_id = 10;
-- 11: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0979407, 4.5898707), 4326) where cliente_id = 11;
-- 12: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0894993, 4.6073248), 4326) where cliente_id = 12;
-- 13: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0889455, 4.6074039), 4326) where cliente_id = 13;
-- 14: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0889566, 4.614286000000001), 4326) where cliente_id = 14;
-- 15: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.087792, 4.6060396), 4326) where cliente_id = 15;
-- 16: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0939657, 4.6096026), 4326) where cliente_id = 16;
-- 17: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0673736, 4.657863), 4326) where cliente_id = 17;
-- 18: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.088433, 4.6046136), 4326) where cliente_id = 18;
-- 19: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0772278, 4.6007801), 4326) where cliente_id = 19;
-- 20: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08836749999999, 4.6072164), 4326) where cliente_id = 20;
-- 21: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0883321, 4.6056295), 4326) where cliente_id = 21;
-- 22: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0832204, 4.606244), 4326) where cliente_id = 22;
-- 23: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0841196, 4.603364399999999), 4326) where cliente_id = 23;
-- 24: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0885629, 4.6071099), 4326) where cliente_id = 24;
-- 25: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0841353, 4.605920999999999), 4326) where cliente_id = 25;
-- 26: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0803328, 4.601399799999999), 4326) where cliente_id = 26;
-- 27: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.080516, 4.600893), 4326) where cliente_id = 27;
-- 28: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07923559999999, 4.6006621), 4326) where cliente_id = 28;
-- 29: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0790023, 4.6006624), 4326) where cliente_id = 29;
-- 30: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.078733, 4.600576999999999), 4326) where cliente_id = 30;
-- 31: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0789996, 4.6014718), 4326) where cliente_id = 31;
-- 32: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0789746, 4.600829399999999), 4326) where cliente_id = 32;
-- 33: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07899619999999, 4.601570600000001), 4326) where cliente_id = 33;
-- 34: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.079021, 4.601646), 4326) where cliente_id = 34;
-- 35: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0803328, 4.601399799999999), 4326) where cliente_id = 35;
-- 36: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0806202, 4.6009605), 4326) where cliente_id = 36;
-- 37: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0793803, 4.601049199999999), 4326) where cliente_id = 37;
-- 38: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07999199999999, 4.601472999999999), 4326) where cliente_id = 38;
-- 39: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0794615, 4.6011362), 4326) where cliente_id = 39;
-- 40: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07962669999999, 4.6016005), 4326) where cliente_id = 40;
-- 41: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09296599999999, 4.583596), 4326) where cliente_id = 41;
-- 42: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0790023, 4.6006624), 4326) where cliente_id = 42;
-- 43: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07380890000002, 4.6111645), 4326) where cliente_id = 43;
-- 44: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0804608, 4.6012471), 4326) where cliente_id = 44;
-- 45: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07997499999999, 4.6014609), 4326) where cliente_id = 45;
-- 46: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0790023, 4.6006624), 4326) where cliente_id = 46;
-- 47: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0804096, 4.6019258), 4326) where cliente_id = 47;
-- 48: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.06889, 4.601909), 4326) where cliente_id = 48;
-- 52: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0844149, 4.6044553), 4326) where cliente_id = 52;
-- 57: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0843237, 4.6043975), 4326) where cliente_id = 57;
-- 59: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0844772, 4.604214799999999), 4326) where cliente_id = 59;
-- 61: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08469649999999, 4.604640799999999), 4326) where cliente_id = 61;
-- 62: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0452919, 4.7209006), 4326) where cliente_id = 62;
-- 63: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0452919, 4.7209006), 4326) where cliente_id = 63;
-- 64: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0452919, 4.7209006), 4326) where cliente_id = 64;
-- 67: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0452919, 4.7209006), 4326) where cliente_id = 67;
-- 68: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0452919, 4.7209006), 4326) where cliente_id = 68;
-- 69: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08045899999999, 4.601757), 4326) where cliente_id = 69;
-- 70: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0804096, 4.6019258), 4326) where cliente_id = 70;
-- 71: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.078914, 4.60062), 4326) where cliente_id = 71;
-- 72: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1060044, 4.5791146), 4326) where cliente_id = 72;
-- 73: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.080041, 4.601351), 4326) where cliente_id = 73;
-- 74: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08061390000002, 4.6016936), 4326) where cliente_id = 74;
-- 75: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0795765, 4.60134), 4326) where cliente_id = 75;
-- 76: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0803731, 4.6013679), 4326) where cliente_id = 76;
-- 77: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08045899999999, 4.601757), 4326) where cliente_id = 77;
-- 78: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0790265, 4.6015545), 4326) where cliente_id = 78;
-- 79: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0786675, 4.6016918), 4326) where cliente_id = 79;
-- 80: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.078964, 4.601725), 4326) where cliente_id = 80;
-- 81: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0796034, 4.6012869), 4326) where cliente_id = 81;
-- 82: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0805256, 4.6016826), 4326) where cliente_id = 82;
-- 83: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.079983, 4.601316000000001), 4326) where cliente_id = 83;
-- 84: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.079169, 4.6013226), 4326) where cliente_id = 84;
-- 85: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0330836, 4.7283438), 4326) where cliente_id = 85;
-- 86: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08045899999999, 4.601757), 4326) where cliente_id = 86;
-- 87: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0797229, 4.601344), 4326) where cliente_id = 87;
-- 88: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07882099999999, 4.6017956), 4326) where cliente_id = 88;
-- 89: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.079962, 4.601186999999999), 4326) where cliente_id = 89;
-- 90: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.079105, 4.60173), 4326) where cliente_id = 90;
-- 91: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08045899999999, 4.601757), 4326) where cliente_id = 91;
-- 92: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08000899999999, 4.601484999999999), 4326) where cliente_id = 92;
-- 93: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.080021, 4.601331), 4326) where cliente_id = 93;
-- 94: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08045899999999, 4.601757), 4326) where cliente_id = 94;
-- 95: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0845209, 4.6049556), 4326) where cliente_id = 95;
-- 96: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0845209, 4.6049556), 4326) where cliente_id = 96;
-- 98: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0841757, 4.6058629), 4326) where cliente_id = 98;
-- 99: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0452919, 4.7209006), 4326) where cliente_id = 99;
-- 101: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0452919, 4.7209006), 4326) where cliente_id = 101;
-- 102: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14287279999999, 4.555229499999999), 4326) where cliente_id = 102;
-- 103: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0845209, 4.6049556), 4326) where cliente_id = 103;
-- 104: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0849843, 4.6065168), 4326) where cliente_id = 104;
-- 108: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1402837, 4.5572501), 4326) where cliente_id = 108;
-- 110: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1402837, 4.5572501), 4326) where cliente_id = 110;
-- 111: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0849147, 4.6064946), 4326) where cliente_id = 111;
-- 112: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0845338, 4.6049351), 4326) where cliente_id = 112;
-- 113: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08469649999999, 4.604640799999999), 4326) where cliente_id = 113;
-- 114: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0983847, 4.6988024), 4326) where cliente_id = 114;
-- 115: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08469649999999, 4.604640799999999), 4326) where cliente_id = 115;
-- 116: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.087792, 4.6060396), 4326) where cliente_id = 116;
-- 117: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1374393, 4.558944299999999), 4326) where cliente_id = 117;
-- 118: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0845338, 4.6049351), 4326) where cliente_id = 118;
-- 119: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0845338, 4.6049351), 4326) where cliente_id = 119;
-- 120: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0845338, 4.6049351), 4326) where cliente_id = 120;
-- 121: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0845338, 4.6049351), 4326) where cliente_id = 121;
-- 122: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0845338, 4.6049351), 4326) where cliente_id = 122;
-- 123: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.084817, 4.6052228), 4326) where cliente_id = 123;
-- 124: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.101686, 4.601119), 4326) where cliente_id = 124;
-- 125: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0735218, 4.6063125), 4326) where cliente_id = 125;
-- 126: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0848726, 4.6101502), 4326) where cliente_id = 126;
-- 127: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.089699, 4.609108), 4326) where cliente_id = 127;
-- 128: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.081318, 4.6034369), 4326) where cliente_id = 128;
-- 129: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08061390000002, 4.6016936), 4326) where cliente_id = 129;
-- 131: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.076086, 4.602298), 4326) where cliente_id = 131;
-- 132: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0697069, 4.602031), 4326) where cliente_id = 132;
-- 133: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0839249, 4.6057549), 4326) where cliente_id = 133;
-- 134: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0759422, 4.6045292), 4326) where cliente_id = 134;
-- 135: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0787556, 4.6040993), 4326) where cliente_id = 135;
-- 136: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08045899999999, 4.601757), 4326) where cliente_id = 136;
-- 137: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08061390000002, 4.6016936), 4326) where cliente_id = 137;
-- 138: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0845338, 4.6049351), 4326) where cliente_id = 138;
-- 139: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0824039, 4.604248699999999), 4326) where cliente_id = 139;
-- 140: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0822584, 4.6044386), 4326) where cliente_id = 140;
-- 141: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1081454, 4.6157733), 4326) where cliente_id = 141;
-- 142: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08163189999999, 4.6072285), 4326) where cliente_id = 142;
-- 144: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0517338, 4.668183099999999), 4326) where cliente_id = 144;
-- 145: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0815333, 4.6026548), 4326) where cliente_id = 145;
-- 146: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08156199999999, 4.602919), 4326) where cliente_id = 146;
-- 148: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0849843, 4.6065168), 4326) where cliente_id = 148;
-- 149: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0897104, 4.6068475), 4326) where cliente_id = 149;
-- 150: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08498930000002, 4.6128323), 4326) where cliente_id = 150;
-- 152: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08860229999999, 4.6098135), 4326) where cliente_id = 152;
-- 153: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0891497, 4.6105507), 4326) where cliente_id = 153;
-- 154: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0913084, 4.618860499999999), 4326) where cliente_id = 154;
-- 155: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.077232, 4.6123986), 4326) where cliente_id = 155;
-- 156: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.078617, 4.608543), 4326) where cliente_id = 156;
-- 157: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0812548, 4.6044455), 4326) where cliente_id = 157;
-- 158: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09447829999999, 4.6058541), 4326) where cliente_id = 158;
-- 159: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.087085, 4.579536), 4326) where cliente_id = 159;
-- 161: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0628172, 4.6413586), 4326) where cliente_id = 161;
-- 162: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.19313439999999, 4.6050327), 4326) where cliente_id = 162;
-- 164: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0827259, 4.6723539), 4326) where cliente_id = 164;
-- 166: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1817305, 4.6002629), 4326) where cliente_id = 166;
-- 167: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1870733, 4.6048494), 4326) where cliente_id = 167;
-- 168: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.17991719999999, 4.6081943), 4326) where cliente_id = 168;
-- 169: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.177651, 4.622938899999999), 4326) where cliente_id = 169;
-- 170: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1854367, 4.620474), 4326) where cliente_id = 170;
-- 171: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.18657999999999, 4.619732), 4326) where cliente_id = 171;
-- 172: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1898405, 4.621829099999999), 4326) where cliente_id = 172;
-- 173: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.186195, 4.6216409), 4326) where cliente_id = 173;
-- 174: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1875956, 4.6260955), 4326) where cliente_id = 174;
-- 175: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.19667489999999, 4.6221142), 4326) where cliente_id = 175;
-- 176: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1935905, 4.619591), 4326) where cliente_id = 176;
-- 177: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1953426, 4.614756), 4326) where cliente_id = 177;
-- 179: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1477776, 4.641439099999999), 4326) where cliente_id = 179;
-- 180: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.147882, 4.633103), 4326) where cliente_id = 180;
-- 181: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1393312, 4.644004), 4326) where cliente_id = 181;
-- 182: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13631509999999, 4.6448763), 4326) where cliente_id = 182;
-- 183: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1295612, 4.6433977), 4326) where cliente_id = 183;
-- 184: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.134266, 4.645369), 4326) where cliente_id = 184;
-- 185: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1620526, 4.6196008), 4326) where cliente_id = 185;
-- 187: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.148161, 4.6400998), 4326) where cliente_id = 187;
-- 189: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14054229999999, 4.6510345), 4326) where cliente_id = 189;
-- 190: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.127709, 4.58141), 4326) where cliente_id = 190;
-- 191: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1226649, 4.576893), 4326) where cliente_id = 191;
-- 192: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1241768, 4.5758218), 4326) where cliente_id = 192;
-- 193: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07223309999999, 4.6325215), 4326) where cliente_id = 193;
-- 195: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0818271, 4.6049706), 4326) where cliente_id = 195;
-- 196: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.090255, 4.5436917), 4326) where cliente_id = 196;
-- 197: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1250486, 4.570722), 4326) where cliente_id = 197;
-- 198: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.125467, 4.571446), 4326) where cliente_id = 198;
-- 199: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.125522, 4.571635), 4326) where cliente_id = 199;
-- 200: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07881920000001, 4.5712515), 4326) where cliente_id = 200;
-- 201: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0987773, 4.5609475), 4326) where cliente_id = 201;
-- 202: ROOFTOP — se movio 16.9 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0245731, 4.7568114), 4326) where cliente_id = 202;
-- 203: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1483993, 4.6341757), 4326) where cliente_id = 203;
-- 205: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14872070000001, 4.6343391), 4326) where cliente_id = 205;
-- 206: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.15393739999999, 4.6327906), 4326) where cliente_id = 206;
-- 208: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.146956, 4.64469), 4326) where cliente_id = 208;
-- 209: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14664739999999, 4.644222), 4326) where cliente_id = 209;
-- 212: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.144527, 4.6448395), 4326) where cliente_id = 212;
-- 213: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14283189999999, 4.6433408), 4326) where cliente_id = 213;
-- 214: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1394679, 4.641333899999999), 4326) where cliente_id = 214;
-- 215: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1359849, 4.6426561), 4326) where cliente_id = 215;
-- 216: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14200199999999, 4.63854), 4326) where cliente_id = 216;
-- 218: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.132012, 4.631418), 4326) where cliente_id = 218;
-- 219: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1306604, 4.6444543), 4326) where cliente_id = 219;
-- 220: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13756579999999, 4.6521356), 4326) where cliente_id = 220;
-- 221: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1292732, 4.6332074), 4326) where cliente_id = 221;
-- 222: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.079689, 4.618132), 4326) where cliente_id = 222;
-- 224: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0852325, 4.603974099999999), 4326) where cliente_id = 224;
-- 225: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08045899999999, 4.601757), 4326) where cliente_id = 225;
-- 226: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08045899999999, 4.601757), 4326) where cliente_id = 226;
-- 227: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08045899999999, 4.601757), 4326) where cliente_id = 227;
-- 228: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0737844, 4.6074263), 4326) where cliente_id = 228;
-- 229: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0714557, 4.609208), 4326) where cliente_id = 229;
-- 230: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12071999999999, 4.559089), 4326) where cliente_id = 230;
-- 231: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.20352729999999, 4.619177), 4326) where cliente_id = 231;
-- 232: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1989328, 4.6230153), 4326) where cliente_id = 232;
-- 234: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.19765799999999, 4.62332), 4326) where cliente_id = 234;
-- 235: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1989516, 4.624346099999999), 4326) where cliente_id = 235;
-- 236: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1962011, 4.6242733), 4326) where cliente_id = 236;
-- 237: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1403378, 4.6405539), 4326) where cliente_id = 237;
-- 238: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1959311, 4.6247167), 4326) where cliente_id = 238;
-- 239: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0980103, 4.6967671), 4326) where cliente_id = 239;
-- 240: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1831452, 4.6279161), 4326) where cliente_id = 240;
-- 249: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.184309, 4.620895), 4326) where cliente_id = 249;
-- 250: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1584681, 4.5931825), 4326) where cliente_id = 250;
-- 251: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.164169, 4.60168), 4326) where cliente_id = 251;
-- 252: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1766323, 4.6035996), 4326) where cliente_id = 252;
-- 253: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.183848, 4.6020037), 4326) where cliente_id = 253;
-- 254: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1817305, 4.6002629), 4326) where cliente_id = 254;
-- 255: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1841355, 4.6036842), 4326) where cliente_id = 255;
-- 256: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1924997, 4.6023651), 4326) where cliente_id = 256;
-- 258: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.19853909999999, 4.6025674), 4326) where cliente_id = 258;
-- 259: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.097777, 4.6971448), 4326) where cliente_id = 259;
-- 260: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1805748, 4.614361800000001), 4326) where cliente_id = 260;
-- 261: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2056084, 4.6084121), 4326) where cliente_id = 261;
-- 263: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10387399999999, 4.574672), 4326) where cliente_id = 263;
-- 264: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.109585, 4.574364), 4326) where cliente_id = 264;
-- 265: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0942647, 4.562058), 4326) where cliente_id = 265;
-- 266: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0942647, 4.562058), 4326) where cliente_id = 266;
-- 267: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.109978, 4.58242), 4326) where cliente_id = 267;
-- 268: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11516069999999, 4.5808537), 4326) where cliente_id = 268;
-- 269: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1214701, 4.580986999999999), 4326) where cliente_id = 269;
-- 271: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13797819999999, 4.5878488), 4326) where cliente_id = 271;
-- 272: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1277291, 4.5791746), 4326) where cliente_id = 272;
-- 273: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1101429, 4.555203), 4326) where cliente_id = 273;
-- 275: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1101429, 4.555203), 4326) where cliente_id = 275;
-- 276: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0763285, 4.6046666), 4326) where cliente_id = 276;
-- 277: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.108001, 4.557322), 4326) where cliente_id = 277;
-- 278: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12506499999999, 4.567702), 4326) where cliente_id = 278;
-- 279: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.099639, 4.579983900000001), 4326) where cliente_id = 279;
-- 280: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1105682, 4.5554631), 4326) where cliente_id = 280;
-- 281: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.112303, 4.555758), 4326) where cliente_id = 281;
-- 282: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1055897, 4.5409739), 4326) where cliente_id = 282;
-- 283: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0804096, 4.6019258), 4326) where cliente_id = 283;
-- 284: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.118084, 4.554223599999999), 4326) where cliente_id = 284;
-- 285: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1087522, 4.5545659), 4326) where cliente_id = 285;
-- 286: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0802633, 4.6015637), 4326) where cliente_id = 286;
-- 288: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12071999999999, 4.559089), 4326) where cliente_id = 288;
-- 289: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.05327199999999, 4.6687839), 4326) where cliente_id = 289;
-- 290: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.081919, 4.603696), 4326) where cliente_id = 290;
-- 291: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09027789999999, 4.6096591), 4326) where cliente_id = 291;
-- 292: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.05256299999999, 4.663538), 4326) where cliente_id = 292;
-- 293: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1485973, 4.6452963), 4326) where cliente_id = 293;
-- 294: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.143902, 4.642768999999999), 4326) where cliente_id = 294;
-- 295: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1278899, 4.633006), 4326) where cliente_id = 295;
-- 297: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1915772, 4.6263242), 4326) where cliente_id = 297;
-- 300: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2009934, 4.6343954), 4326) where cliente_id = 300;
-- 303: GEOMETRIC_CENTER — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.157524, 4.6234591), 4326) where cliente_id = 303;
-- 304: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.19740159999999, 4.6019809), 4326) where cliente_id = 304;
-- 305: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.19787, 4.609323), 4326) where cliente_id = 305;
-- 306: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.144481, 4.646264), 4326) where cliente_id = 306;
-- 307: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1165252, 4.559565099999999), 4326) where cliente_id = 307;
-- 308: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.118084, 4.554223599999999), 4326) where cliente_id = 308;
-- 309: GEOMETRIC_CENTER — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1351657, 4.660274), 4326) where cliente_id = 309;
-- 310: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1088383, 4.6307461), 4326) where cliente_id = 310;
-- 312: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0930905, 4.6778118), 4326) where cliente_id = 312;
-- 313: GEOMETRIC_CENTER — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0882113, 4.585735), 4326) where cliente_id = 313;
-- 314: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.06943, 4.61238), 4326) where cliente_id = 314;
-- 315: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12780719999999, 4.583872), 4326) where cliente_id = 315;
-- 318: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1647342, 4.6177715), 4326) where cliente_id = 318;
-- 319: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.17204389999999, 4.6145462), 4326) where cliente_id = 319;
-- 321: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.19657160000001, 4.628595199999999), 4326) where cliente_id = 321;
-- 322: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.18563619999999, 4.621015), 4326) where cliente_id = 322;
-- 323: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1360979, 4.641467599999999), 4326) where cliente_id = 323;
-- 324: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1889204, 4.6154408), 4326) where cliente_id = 324;
-- 326: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1949526, 4.6104376), 4326) where cliente_id = 326;
-- 327: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.195441, 4.61001), 4326) where cliente_id = 327;
-- 328: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1844782, 4.606513899999999), 4326) where cliente_id = 328;
-- 329: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.137019, 4.653828), 4326) where cliente_id = 329;
-- 330: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.18397399999999, 4.606946), 4326) where cliente_id = 330;
-- 331: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.147257, 4.647087), 4326) where cliente_id = 331;
-- 332: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.05256299999999, 4.663538), 4326) where cliente_id = 332;
-- 333: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0764822, 4.6048038), 4326) where cliente_id = 333;
-- 334: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0888329, 4.600885), 4326) where cliente_id = 334;
-- 335: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0844575, 4.610269499999999), 4326) where cliente_id = 335;
-- 336: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0849843, 4.6065168), 4326) where cliente_id = 336;
-- 337: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08498, 4.606593), 4326) where cliente_id = 337;
-- 338: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.079245, 4.614974999999999), 4326) where cliente_id = 338;
-- 339: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10083, 4.587416), 4326) where cliente_id = 339;
-- 340: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0880689, 4.609886599999999), 4326) where cliente_id = 340;
-- 341: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07953250000001, 4.6224815), 4326) where cliente_id = 341;
-- 342: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12780719999999, 4.583872), 4326) where cliente_id = 342;
-- 343: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0830289, 4.6046331), 4326) where cliente_id = 343;
-- 344: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13186770000002, 4.6025444), 4326) where cliente_id = 344;
-- 345: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.075471, 4.6070251), 4326) where cliente_id = 345;
-- 346: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0763446, 4.6050342), 4326) where cliente_id = 346;
-- 347: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0766411, 4.600018599999999), 4326) where cliente_id = 347;
-- 348: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0810558, 4.6032763), 4326) where cliente_id = 348;
-- 349: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08502709999999, 4.6040263), 4326) where cliente_id = 349;
-- 350: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0835638, 4.606389), 4326) where cliente_id = 350;
-- 351: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08466380000002, 4.609278499999999), 4326) where cliente_id = 351;
-- 352: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0866408, 4.6129479), 4326) where cliente_id = 352;
-- 353: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0875106, 4.6123027), 4326) where cliente_id = 353;
-- 354: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08945299999999, 4.607661999999999), 4326) where cliente_id = 354;
-- 355: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0910287, 4.6071048), 4326) where cliente_id = 355;
-- 356: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0883425, 4.6044526), 4326) where cliente_id = 356;
-- 357: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0895941, 4.604038399999999), 4326) where cliente_id = 357;
-- 358: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.075471, 4.6070251), 4326) where cliente_id = 358;
-- 359: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1023901, 4.5753097), 4326) where cliente_id = 359;
-- 360: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1007874, 4.5744783), 4326) where cliente_id = 360;
-- 361: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1053896, 4.5775624), 4326) where cliente_id = 361;
-- 362: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1055283, 4.577647799999999), 4326) where cliente_id = 362;
-- 363: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.071866, 4.661260400000001), 4326) where cliente_id = 363;
-- 364: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1071702, 4.5786098), 4326) where cliente_id = 364;
-- 365: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.115402, 4.567794), 4326) where cliente_id = 365;
-- 366: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1191253, 4.5678779), 4326) where cliente_id = 366;
-- 368: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11420319999999, 4.5678105), 4326) where cliente_id = 368;
-- 369: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1254412, 4.5708455), 4326) where cliente_id = 369;
-- 370: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.125395, 4.5711755), 4326) where cliente_id = 370;
-- 371: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.118197, 4.568712), 4326) where cliente_id = 371;
-- 372: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.090255, 4.5436917), 4326) where cliente_id = 372;
-- 373: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12561509999999, 4.5724464), 4326) where cliente_id = 373;
-- 374: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12571969999999, 4.572883399999999), 4326) where cliente_id = 374;
-- 375: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1251544, 4.5731837), 4326) where cliente_id = 375;
-- 376: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1248969, 4.5753603), 4326) where cliente_id = 376;
-- 377: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1269694, 4.5779036), 4326) where cliente_id = 377;
-- 378: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1269694, 4.5779036), 4326) where cliente_id = 378;
-- 379: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.081879, 4.5663189), 4326) where cliente_id = 379;
-- 380: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1927097, 4.5936483), 4326) where cliente_id = 380;
-- 381: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2208057, 4.5811588), 4326) where cliente_id = 381;
-- 382: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1112631, 4.6563603), 4326) where cliente_id = 382;
-- 383: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1112703, 4.656371), 4326) where cliente_id = 383;
-- 384: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.134044, 4.6146379), 4326) where cliente_id = 384;
-- 385: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11732409999999, 4.6632749), 4326) where cliente_id = 385;
-- 386: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11433819999999, 4.6651998), 4326) where cliente_id = 386;
-- 387: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11719, 4.6685775), 4326) where cliente_id = 387;
-- 388: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.119314, 4.669373999999999), 4326) where cliente_id = 388;
-- 389: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1199888, 4.6685951), 4326) where cliente_id = 389;
-- 390: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1196768, 4.6663098), 4326) where cliente_id = 390;
-- 391: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1222525, 4.6694949), 4326) where cliente_id = 391;
-- 392: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1245677, 4.6714736), 4326) where cliente_id = 392;
-- 393: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1247261, 4.6716161), 4326) where cliente_id = 393;
-- 394: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1262579, 4.6659596), 4326) where cliente_id = 394;
-- 395: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12661469999999, 4.6656017), 4326) where cliente_id = 395;
-- 396: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1228989, 4.6631338), 4326) where cliente_id = 396;
-- 397: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.112791, 4.537798), 4326) where cliente_id = 397;
-- 398: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07910059999999, 4.6006676), 4326) where cliente_id = 398;
-- 399: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0800227, 4.6013429), 4326) where cliente_id = 399;
-- 400: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0804096, 4.6019258), 4326) where cliente_id = 400;
-- 401: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08045899999999, 4.601757), 4326) where cliente_id = 401;
-- 402: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08135779999999, 4.6028589), 4326) where cliente_id = 402;
-- 403: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.081464, 4.6031548), 4326) where cliente_id = 403;
-- 404: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0604693, 4.6581317), 4326) where cliente_id = 404;
-- 405: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0809613, 4.6032551), 4326) where cliente_id = 405;
-- 406: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0809994, 4.603452799999999), 4326) where cliente_id = 406;
-- 407: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0513689, 4.675539), 4326) where cliente_id = 407;
-- 408: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0811543, 4.6050643), 4326) where cliente_id = 408;
-- 409: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.081996, 4.603865), 4326) where cliente_id = 409;
-- 410: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0846248, 4.605125699999999), 4326) where cliente_id = 410;
-- 411: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0848503, 4.6066625), 4326) where cliente_id = 411;
-- 412: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08498, 4.606593), 4326) where cliente_id = 412;
-- 413: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0849843, 4.6065168), 4326) where cliente_id = 413;
-- 415: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1428214, 4.6684906), 4326) where cliente_id = 415;
-- 416: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1428214, 4.6684906), 4326) where cliente_id = 416;
-- 417: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14429729999999, 4.670764699999999), 4326) where cliente_id = 417;
-- 418: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14624359999999, 4.6696041), 4326) where cliente_id = 418;
-- 419: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1487229, 4.66691), 4326) where cliente_id = 419;
-- 420: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.148799, 4.671126), 4326) where cliente_id = 420;
-- 421: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1479102, 4.671835499999999), 4326) where cliente_id = 421;
-- 422: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.147564, 4.671735), 4326) where cliente_id = 422;
-- 423: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1463708, 4.6731139), 4326) where cliente_id = 423;
-- 424: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14631899999999, 4.6730879), 4326) where cliente_id = 424;
-- 425: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14636639999999, 4.6734934), 4326) where cliente_id = 425;
-- 426: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1466524, 4.6734821), 4326) where cliente_id = 426;
-- 427: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14701160000001, 4.6739456), 4326) where cliente_id = 427;
-- 428: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1473718, 4.674403), 4326) where cliente_id = 428;
-- 429: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1112615, 4.6563579), 4326) where cliente_id = 429;
-- 430: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0962815, 4.6361646), 4326) where cliente_id = 430;
-- 431: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.094735, 4.633362), 4326) where cliente_id = 431;
-- 432: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08901, 4.631227), 4326) where cliente_id = 432;
-- 433: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0873264, 4.628669800000001), 4326) where cliente_id = 433;
-- 434: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08654589999999, 4.6294148), 4326) where cliente_id = 434;
-- 435: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0864394, 4.629886), 4326) where cliente_id = 435;
-- 436: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1559518, 4.6858618), 4326) where cliente_id = 436;
-- 437: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.155754, 4.68575), 4326) where cliente_id = 437;
-- 438: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1535397, 4.680575), 4326) where cliente_id = 438;
-- 439: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.15348879999999, 4.6805299), 4326) where cliente_id = 439;
-- 440: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.152109, 4.680089), 4326) where cliente_id = 440;
-- 441: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.15165499999999, 4.679762999999999), 4326) where cliente_id = 441;
-- 442: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11968999999999, 4.6654503), 4326) where cliente_id = 442;
-- 443: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10930669999999, 4.6525595), 4326) where cliente_id = 443;
-- 444: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1117459, 4.651985), 4326) where cliente_id = 444;
-- 445: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1165283, 4.6573541), 4326) where cliente_id = 445;
-- 446: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1117229, 4.6584348), 4326) where cliente_id = 446;
-- 447: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1352512, 4.6784503), 4326) where cliente_id = 447;
-- 448: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1361034, 4.6790392), 4326) where cliente_id = 448;
-- 449: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.134737, 4.680842), 4326) where cliente_id = 449;
-- 450: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1342476, 4.681187899999999), 4326) where cliente_id = 450;
-- 451: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1383941, 4.6816531), 4326) where cliente_id = 451;
-- 453: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11535909999999, 4.5825946), 4326) where cliente_id = 453;
-- 454: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.117848, 4.5821096), 4326) where cliente_id = 454;
-- 455: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1494948, 4.6203063), 4326) where cliente_id = 455;
-- 457: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1259594, 4.584629899999999), 4326) where cliente_id = 457;
-- 458: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12532879999999, 4.609846), 4326) where cliente_id = 458;
-- 459: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1557475, 4.6048877), 4326) where cliente_id = 459;
-- 460: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1367429, 4.5945021), 4326) where cliente_id = 460;
-- 461: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1368561, 4.5945262), 4326) where cliente_id = 461;
-- 462: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1382639, 4.5908155), 4326) where cliente_id = 462;
-- 463: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13769599999999, 4.5872054), 4326) where cliente_id = 463;
-- 465: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1315479, 4.56346), 4326) where cliente_id = 465;
-- 466: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.129587, 4.5644746), 4326) where cliente_id = 466;
-- 467: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14176719999999, 4.5927697), 4326) where cliente_id = 467;
-- 468: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1417149, 4.5916405), 4326) where cliente_id = 468;
-- 469: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1419911, 4.5905151), 4326) where cliente_id = 469;
-- 470: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14150099999999, 4.587986), 4326) where cliente_id = 470;
-- 471: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.130751, 4.5839367), 4326) where cliente_id = 471;
-- 472: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1346527, 4.585388099999999), 4326) where cliente_id = 472;
-- 473: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1205185, 4.5912372), 4326) where cliente_id = 473;
-- 474: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1114486, 4.5885902), 4326) where cliente_id = 474;
-- 475: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1114486, 4.5885902), 4326) where cliente_id = 475;
-- 476: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1094632, 4.588591399999999), 4326) where cliente_id = 476;
-- 477: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1628992, 4.550881), 4326) where cliente_id = 477;
-- 479: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.110073, 4.585227199999999), 4326) where cliente_id = 479;
-- 480: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.111665, 4.585537), 4326) where cliente_id = 480;
-- 481: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1310234, 4.6852258), 4326) where cliente_id = 481;
-- 482: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13374739999999, 4.6818687), 4326) where cliente_id = 482;
-- 483: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1344733, 4.6820909), 4326) where cliente_id = 483;
-- 484: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14041999999999, 4.677376), 4326) where cliente_id = 484;
-- 485: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.144187, 4.676582), 4326) where cliente_id = 485;
-- 486: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1447397, 4.67542), 4326) where cliente_id = 486;
-- 487: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14915359999999, 4.675424899999999), 4326) where cliente_id = 487;
-- 488: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14916219999999, 4.6765761), 4326) where cliente_id = 488;
-- 489: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14474969999999, 4.6803157), 4326) where cliente_id = 489;
-- 490: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1490795, 4.6920597), 4326) where cliente_id = 490;
-- 491: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.15204419999999, 4.6939711), 4326) where cliente_id = 491;
-- 492: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.166935, 4.695635999999999), 4326) where cliente_id = 492;
-- 493: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1648529, 4.6955111), 4326) where cliente_id = 493;
-- 494: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.16673899999999, 4.6961959), 4326) where cliente_id = 494;
-- 495: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.16764549999999, 4.6966056), 4326) where cliente_id = 495;
-- 496: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.16887, 4.692899), 4326) where cliente_id = 496;
-- 498: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.16615399999999, 4.6819182), 4326) where cliente_id = 498;
-- 499: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.16977039999999, 4.679797700000001), 4326) where cliente_id = 499;
-- 500: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1181654, 4.5676853), 4326) where cliente_id = 500;
-- 501: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09633199999999, 4.636304), 4326) where cliente_id = 501;
-- 503: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1304378, 4.6538129), 4326) where cliente_id = 503;
-- 504: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1288843, 4.6646269), 4326) where cliente_id = 504;
-- 505: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1332682, 4.6693786), 4326) where cliente_id = 505;
-- 506: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13356399999999, 4.669508), 4326) where cliente_id = 506;
-- 507: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1371399, 4.6718079), 4326) where cliente_id = 507;
-- 508: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.137993, 4.6711852), 4326) where cliente_id = 508;
-- 509: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14251999999999, 4.66798), 4326) where cliente_id = 509;
-- 510: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.140585, 4.669036999999999), 4326) where cliente_id = 510;
-- 511: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1412467, 4.6673231), 4326) where cliente_id = 511;
-- 512: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1365205, 4.6659647), 4326) where cliente_id = 512;
-- 513: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.152083, 4.6793456), 4326) where cliente_id = 513;
-- 514: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0750822, 4.60521), 4326) where cliente_id = 514;
-- 515: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1491131, 4.6785185), 4326) where cliente_id = 515;
-- 516: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1491131, 4.6785185), 4326) where cliente_id = 516;
-- 517: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.147932, 4.6778373), 4326) where cliente_id = 517;
-- 518: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14765539999999, 4.6779119), 4326) where cliente_id = 518;
-- 519: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1504097, 4.6812341), 4326) where cliente_id = 519;
-- 520: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1506672, 4.6821678), 4326) where cliente_id = 520;
-- 521: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14788899999999, 4.685742299999999), 4326) where cliente_id = 521;
-- 522: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1464213, 4.686815999999999), 4326) where cliente_id = 522;
-- 523: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1457558, 4.6853015), 4326) where cliente_id = 523;
-- 524: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1419257, 4.684247099999999), 4326) where cliente_id = 524;
-- 525: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1370139, 4.5586329), 4326) where cliente_id = 525;
-- 526: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1336067, 4.5807627), 4326) where cliente_id = 526;
-- 528: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1632202, 4.588705399999999), 4326) where cliente_id = 528;
-- 529: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08656959999999, 4.5797005), 4326) where cliente_id = 529;
-- 531: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.17252289999999, 4.592813), 4326) where cliente_id = 531;
-- 532: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1455953, 4.5694632), 4326) where cliente_id = 532;
-- 533: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1457545, 4.5695961), 4326) where cliente_id = 533;
-- 534: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1460797, 4.5673163), 4326) where cliente_id = 534;
-- 535: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.161969, 4.589432), 4326) where cliente_id = 535;
-- 536: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.165677, 4.587738), 4326) where cliente_id = 536;
-- 537: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1466715, 4.5668254), 4326) where cliente_id = 537;
-- 538: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14751, 4.5673613), 4326) where cliente_id = 538;
-- 539: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1882732, 4.6192825), 4326) where cliente_id = 539;
-- 540: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1548181, 4.5750035), 4326) where cliente_id = 540;
-- 541: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.159535, 4.5487585), 4326) where cliente_id = 541;
-- 542: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.16045, 4.5483501), 4326) where cliente_id = 542;
-- 543: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1755677, 4.5766456), 4326) where cliente_id = 543;
-- 544: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1366908, 4.5374142), 4326) where cliente_id = 544;
-- 545: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14632739999999, 4.588297000000001), 4326) where cliente_id = 545;
-- 546: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1483324, 4.5885482), 4326) where cliente_id = 546;
-- 548: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1744872, 4.594612199999999), 4326) where cliente_id = 548;
-- 549: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13987759999999, 4.550609), 4326) where cliente_id = 549;
-- 550: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13987759999999, 4.550609), 4326) where cliente_id = 550;
-- 551: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1414446, 4.5500588), 4326) where cliente_id = 551;
-- 552: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1403162, 4.550361), 4326) where cliente_id = 552;
-- 553: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14904, 4.546886), 4326) where cliente_id = 553;
-- 554: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14808699999999, 4.546501), 4326) where cliente_id = 554;
-- 555: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1351731, 4.555208100000001), 4326) where cliente_id = 555;
-- 556: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1383369, 4.5422771), 4326) where cliente_id = 556;
-- 557: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.139054, 4.538828), 4326) where cliente_id = 557;
-- 558: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.138605, 4.5467069), 4326) where cliente_id = 558;
-- 559: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1402059, 4.5524565), 4326) where cliente_id = 559;
-- 561: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.138621, 4.559241), 4326) where cliente_id = 561;
-- 562: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.146332, 4.5576332), 4326) where cliente_id = 562;
-- 563: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.147468, 4.5606859), 4326) where cliente_id = 563;
-- 564: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1485892, 4.560031599999999), 4326) where cliente_id = 564;
-- 565: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09216160000001, 4.5988386), 4326) where cliente_id = 565;
-- 566: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14977139999999, 4.5630082), 4326) where cliente_id = 566;
-- 567: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1811319, 4.5813248), 4326) where cliente_id = 567;
-- 568: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1811319, 4.5813248), 4326) where cliente_id = 568;
-- 569: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1598006, 4.550801499999999), 4326) where cliente_id = 569;
-- 570: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.15991319999999, 4.5503433), 4326) where cliente_id = 570;
-- 571: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1554467, 4.570320199999999), 4326) where cliente_id = 571;
-- 572: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1577645, 4.5917381), 4326) where cliente_id = 572;
-- 573: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1573823, 4.590504699999999), 4326) where cliente_id = 573;
-- 574: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1654648, 4.5885171), 4326) where cliente_id = 574;
-- 575: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1654648, 4.5885171), 4326) where cliente_id = 575;
-- 576: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10266450000002, 4.677086399999999), 4326) where cliente_id = 576;
-- 577: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.16860810000001, 4.5864683), 4326) where cliente_id = 577;
-- 578: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.16860810000001, 4.5864683), 4326) where cliente_id = 578;
-- 579: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1672785, 4.580612400000001), 4326) where cliente_id = 579;
-- 580: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1792032, 4.5908234), 4326) where cliente_id = 580;
-- 581: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1816023, 4.590256699999999), 4326) where cliente_id = 581;
-- 582: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1451177, 4.551339), 4326) where cliente_id = 582;
-- 583: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.149912, 4.547009200000001), 4326) where cliente_id = 583;
-- 584: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.149912, 4.547009200000001), 4326) where cliente_id = 584;
-- 585: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1635118, 4.575800099999999), 4326) where cliente_id = 585;
-- 586: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1632202, 4.588705399999999), 4326) where cliente_id = 586;
-- 588: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1720357, 4.5921277), 4326) where cliente_id = 588;
-- 589: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0921748, 4.5502537), 4326) where cliente_id = 589;
-- 590: GEOMETRIC_CENTER — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0777969, 4.5809318), 4326) where cliente_id = 590;
-- 591: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0950359, 4.587461999999999), 4326) where cliente_id = 591;
-- 592: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.086792, 4.5791913), 4326) where cliente_id = 592;
-- 593: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0932648, 4.5842113), 4326) where cliente_id = 593;
-- 594: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.095978, 4.581341), 4326) where cliente_id = 594;
-- 595: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0841362, 4.5914494), 4326) where cliente_id = 595;
-- 596: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1263422, 4.619731), 4326) where cliente_id = 596;
-- 597: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0849607, 4.5923434), 4326) where cliente_id = 597;
-- 598: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0935891, 4.570765499999999), 4326) where cliente_id = 598;
-- 599: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1314321, 4.6097891), 4326) where cliente_id = 599;
-- 600: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0918244, 4.5652555), 4326) where cliente_id = 600;
-- 601: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.073876, 4.5768851), 4326) where cliente_id = 601;
-- 602: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1018239, 4.564991), 4326) where cliente_id = 602;
-- 603: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0983469, 4.5581265), 4326) where cliente_id = 603;
-- 604: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1494948, 4.6203063), 4326) where cliente_id = 604;
-- 605: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0870438, 4.5850066), 4326) where cliente_id = 605;
-- 606: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09991819999999, 4.5486339), 4326) where cliente_id = 606;
-- 607: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1086567, 4.554737100000001), 4326) where cliente_id = 607;
-- 608: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1186661, 4.5548784), 4326) where cliente_id = 608;
-- 609: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1067557, 4.5452526), 4326) where cliente_id = 609;
-- 610: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.17859059999999, 4.6167417), 4326) where cliente_id = 610;
-- 611: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.17859059999999, 4.6167417), 4326) where cliente_id = 611;
-- 612: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0690133, 4.5898379), 4326) where cliente_id = 612;
-- 613: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0911941, 4.5294054), 4326) where cliente_id = 613;
-- 614: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08677829999999, 4.5468655), 4326) where cliente_id = 614;
-- 615: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.093513, 4.570679), 4326) where cliente_id = 615;
-- 616: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10889449999999, 4.5568946), 4326) where cliente_id = 616;
-- 617: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0892307, 4.564922399999999), 4326) where cliente_id = 617;
-- 618: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0762302, 4.603294), 4326) where cliente_id = 618;
-- 619: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0873476, 4.5852464), 4326) where cliente_id = 619;
-- 620: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.100332, 4.5698636), 4326) where cliente_id = 620;
-- 623: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0842737, 4.5922811), 4326) where cliente_id = 623;
-- 624: ROOFTOP — se movio 18.7 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08765799999999, 4.542446), 4326) where cliente_id = 624;
-- 625: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08677999999999, 4.5468608), 4326) where cliente_id = 625;
-- 626: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08794999999999, 4.544461), 4326) where cliente_id = 626;
-- 627: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0834575, 4.544029), 4326) where cliente_id = 627;
-- 628: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.092631, 4.59036), 4326) where cliente_id = 628;
-- 629: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0885535, 4.530196), 4326) where cliente_id = 629;
-- 630: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0885535, 4.530196), 4326) where cliente_id = 630;
-- 631: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0901995, 4.5172661), 4326) where cliente_id = 631;
-- 632: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07848109999999, 4.5825799), 4326) where cliente_id = 632;
-- 633: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0725214, 4.5944375), 4326) where cliente_id = 633;
-- 637: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1595549, 4.651517999999999), 4326) where cliente_id = 637;
-- 640: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1081976, 4.5648683), 4326) where cliente_id = 640;
-- 642: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.178685, 4.6108112), 4326) where cliente_id = 642;
-- 646: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1774231, 4.6468879), 4326) where cliente_id = 646;
-- 648: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.15649700000002, 4.6368108), 4326) where cliente_id = 648;
-- 649: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0901382, 4.609779), 4326) where cliente_id = 649;
-- 652: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.239595, 4.5608201), 4326) where cliente_id = 652;
-- 656: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.16667009999999, 4.6240463), 4326) where cliente_id = 656;
-- 662: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1202687, 4.5776192), 4326) where cliente_id = 662;
-- 683: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2378703, 4.529584499999999), 4326) where cliente_id = 683;
-- 684: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2378703, 4.529584499999999), 4326) where cliente_id = 684;
-- 685: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2378703, 4.529584499999999), 4326) where cliente_id = 685;
-- 687: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0920556, 4.520380600000001), 4326) where cliente_id = 687;
-- 688: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.261105, 4.490666), 4326) where cliente_id = 688;
-- 689: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1527195, 4.6505664), 4326) where cliente_id = 689;
-- 690: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.02596489999999, 4.721720299999999), 4326) where cliente_id = 690;
-- 693: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1621229, 4.6436003), 4326) where cliente_id = 693;
-- 694: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.15576349999999, 4.6382084), 4326) where cliente_id = 694;
-- 696: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2603255, 4.4878529), 4326) where cliente_id = 696;
-- 697: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.25990709999999, 4.488264399999999), 4326) where cliente_id = 697;
-- 698: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1557475, 4.6048877), 4326) where cliente_id = 698;
-- 699: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.169501, 4.623438), 4326) where cliente_id = 699;
-- 700: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1471011, 4.649383900000001), 4326) where cliente_id = 700;
-- 702: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.15970879999999, 4.639967599999999), 4326) where cliente_id = 702;
-- 704: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1708663, 4.6320302), 4326) where cliente_id = 704;
-- 705: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1908708, 4.6226106), 4326) where cliente_id = 705;
-- 713: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0951243, 4.5504292), 4326) where cliente_id = 713;
-- 714: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1134649, 4.5444511), 4326) where cliente_id = 714;
-- 715: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0889337, 4.5618209), 4326) where cliente_id = 715;
-- 716: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0925204, 4.5487058), 4326) where cliente_id = 716;
-- 717: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09271079999999, 4.548669299999999), 4326) where cliente_id = 717;
-- 718: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10118, 4.561932), 4326) where cliente_id = 718;
-- 719: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07151809999999, 4.5864403), 4326) where cliente_id = 719;
-- 720: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1127437, 4.5554522), 4326) where cliente_id = 720;
-- 721: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1127437, 4.5554522), 4326) where cliente_id = 721;
-- 722: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11689009999999, 4.5580109), 4326) where cliente_id = 722;
-- 723: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.073927, 4.598809999999999), 4326) where cliente_id = 723;
-- 724: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0891482, 4.5758364), 4326) where cliente_id = 724;
-- 725: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1431954, 4.6002877), 4326) where cliente_id = 725;
-- 726: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0993165, 4.4902506), 4326) where cliente_id = 726;
-- 727: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0718267, 4.580886899999999), 4326) where cliente_id = 727;
-- 728: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.092265, 4.533501999999999), 4326) where cliente_id = 728;
-- 729: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0875417, 4.5335755), 4326) where cliente_id = 729;
-- 730: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09412209999999, 4.547624799999999), 4326) where cliente_id = 730;
-- 731: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1066693, 4.5488919), 4326) where cliente_id = 731;
-- 733: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1205296, 4.5222411), 4326) where cliente_id = 733;
-- 734: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11981, 4.5090758), 4326) where cliente_id = 734;
-- 735: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0993124, 4.5879053), 4326) where cliente_id = 735;
-- 736: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11462159999999, 4.539642499999999), 4326) where cliente_id = 736;
-- 737: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0955329, 4.5978183), 4326) where cliente_id = 737;
-- 738: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09490629999999, 4.5992425), 4326) where cliente_id = 738;
-- 739: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09396799999999, 4.6013258), 4326) where cliente_id = 739;
-- 740: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10727349999999, 4.5911385), 4326) where cliente_id = 740;
-- 741: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2230107, 4.577224), 4326) where cliente_id = 741;
-- 742: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.21152099999999, 4.5820857), 4326) where cliente_id = 742;
-- 743: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.23204419999999, 4.5697709), 4326) where cliente_id = 743;
-- 744: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2259009, 4.575653), 4326) where cliente_id = 744;
-- 745: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.22426399999999, 4.5906642), 4326) where cliente_id = 745;
-- 746: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2324233, 4.5714278), 4326) where cliente_id = 746;
-- 747: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2175579, 4.5786939), 4326) where cliente_id = 747;
-- 748: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1816827, 4.5842085), 4326) where cliente_id = 748;
-- 749: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.21768829999999, 4.5808404), 4326) where cliente_id = 749;
-- 750: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2186887, 4.583521699999999), 4326) where cliente_id = 750;
-- 751: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.23434499999999, 4.564451), 4326) where cliente_id = 751;
-- 752: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2140118, 4.5746318), 4326) where cliente_id = 752;
-- 753: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2125047, 4.578020299999999), 4326) where cliente_id = 753;
-- 754: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.213048, 4.578911), 4326) where cliente_id = 754;
-- 756: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2049059, 4.593546), 4326) where cliente_id = 756;
-- 757: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.23709629999999, 4.569658899999999), 4326) where cliente_id = 757;
-- 758: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.21603499999999, 4.587098), 4326) where cliente_id = 758;
-- 759: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2376523, 4.574900599999999), 4326) where cliente_id = 759;
-- 760: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2376523, 4.574900599999999), 4326) where cliente_id = 760;
-- 761: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.210962, 4.580913), 4326) where cliente_id = 761;
-- 762: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.21152099999999, 4.5820857), 4326) where cliente_id = 762;
-- 763: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2113282, 4.5818819), 4326) where cliente_id = 763;
-- 764: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2043331, 4.5824394), 4326) where cliente_id = 764;
-- 765: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2051613, 4.584286899999999), 4326) where cliente_id = 765;
-- 766: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2427834, 4.579627), 4326) where cliente_id = 766;
-- 767: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2427834, 4.579627), 4326) where cliente_id = 767;
-- 768: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.19802109999999, 4.583427599999999), 4326) where cliente_id = 768;
-- 769: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.24603979999999, 4.5780331), 4326) where cliente_id = 769;
-- 771: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.224277, 4.582263999999999), 4326) where cliente_id = 771;
-- 772: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2386944, 4.5797852), 4326) where cliente_id = 772;
-- 773: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1962045, 4.591790100000001), 4326) where cliente_id = 773;
-- 774: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.196202, 4.5920208), 4326) where cliente_id = 774;
-- 775: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1960391, 4.5917367), 4326) where cliente_id = 775;
-- 776: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.19399899999999, 4.587591), 4326) where cliente_id = 776;
-- 777: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1909266, 4.5965374), 4326) where cliente_id = 777;
-- 778: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.230055, 4.589339), 4326) where cliente_id = 778;
-- 779: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.22293429999999, 4.5798863), 4326) where cliente_id = 779;
-- 780: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.238573, 4.5796789), 4326) where cliente_id = 780;
-- 781: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.22363250000001, 4.588268), 4326) where cliente_id = 781;
-- 782: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.241479, 4.578284), 4326) where cliente_id = 782;
-- 783: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2081852, 4.5888429), 4326) where cliente_id = 783;
-- 784: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2433811, 4.5758987), 4326) where cliente_id = 784;
-- 785: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2050478, 4.5919437), 4326) where cliente_id = 785;
-- 786: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.200383, 4.5904435), 4326) where cliente_id = 786;
-- 787: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1980335, 4.59028), 4326) where cliente_id = 787;
-- 788: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1981625, 4.590349199999999), 4326) where cliente_id = 788;
-- 789: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1982045, 4.590370699999999), 4326) where cliente_id = 789;
-- 790: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2217398, 4.5798607), 4326) where cliente_id = 790;
-- 791: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2457222, 4.5774784), 4326) where cliente_id = 791;
-- 792: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1955689, 4.587105999999999), 4326) where cliente_id = 792;
-- 793: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1923662, 4.58711), 4326) where cliente_id = 793;
-- 795: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.23992199999999, 4.5690208), 4326) where cliente_id = 795;
-- 796: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2407649, 4.559111), 4326) where cliente_id = 796;
-- 797: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.23826869999999, 4.5739717), 4326) where cliente_id = 797;
-- 798: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2373613, 4.5753791), 4326) where cliente_id = 798;
-- 799: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.219039, 4.5901083), 4326) where cliente_id = 799;
-- 800: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.22344269999999, 4.5898113), 4326) where cliente_id = 800;
-- 801: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2217392, 4.5881769), 4326) where cliente_id = 801;
-- 802: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1930919, 4.589361999999999), 4326) where cliente_id = 802;
-- 803: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.21677369999999, 4.5783514), 4326) where cliente_id = 803;
-- 804: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2085657, 4.5830514), 4326) where cliente_id = 804;
-- 805: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2190261, 4.5768356), 4326) where cliente_id = 805;
-- 806: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2190261, 4.5768356), 4326) where cliente_id = 806;
-- 807: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2158827, 4.5798825), 4326) where cliente_id = 807;
-- 808: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2048641, 4.5816623), 4326) where cliente_id = 808;
-- 809: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2160509, 4.580052999999999), 4326) where cliente_id = 809;
-- 810: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2242186, 4.575241699999999), 4326) where cliente_id = 810;
-- 811: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2141771, 4.5819019), 4326) where cliente_id = 811;
-- 812: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.213729, 4.5821649), 4326) where cliente_id = 812;
-- 813: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.20168319999999, 4.5809399), 4326) where cliente_id = 813;
-- 814: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.22242, 4.5800979), 4326) where cliente_id = 814;
-- 815: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2394304, 4.5606045), 4326) where cliente_id = 815;
-- 816: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1975628, 4.5906049), 4326) where cliente_id = 816;
-- 817: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2114592, 4.5834917), 4326) where cliente_id = 817;
-- 818: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1951879, 4.5917572), 4326) where cliente_id = 818;
-- 819: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1909977, 4.593878699999999), 4326) where cliente_id = 819;
-- 820: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.20003840000001, 4.5798692), 4326) where cliente_id = 820;
-- 821: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2164165, 4.5834702), 4326) where cliente_id = 821;
-- 822: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2361382, 4.5646968), 4326) where cliente_id = 822;
-- 823: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.19527080000002, 4.5948234), 4326) where cliente_id = 823;
-- 824: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.19893379999999, 4.5786207), 4326) where cliente_id = 824;
-- 825: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2235812, 4.5882382), 4326) where cliente_id = 825;
-- 826: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.19944029999999, 4.5917772), 4326) where cliente_id = 826;
-- 827: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11949899999999, 4.669168), 4326) where cliente_id = 827;
-- 828: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10673899999999, 4.586701), 4326) where cliente_id = 828;
-- 831: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1481027, 4.6200397), 4326) where cliente_id = 831;
-- 832: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1158693, 4.510466399999999), 4326) where cliente_id = 832;
-- 834: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0998046, 4.4874595), 4326) where cliente_id = 834;
-- 835: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1256488, 4.615208), 4326) where cliente_id = 835;
-- 836: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10385099999999, 4.591595000000001), 4326) where cliente_id = 836;
-- 837: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1039412, 4.5913978), 4326) where cliente_id = 837;
-- 838: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1082098, 4.5939021), 4326) where cliente_id = 838;
-- 839: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.102542, 4.583969), 4326) where cliente_id = 839;
-- 841: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1293757, 4.6130204), 4326) where cliente_id = 841;
-- 842: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10290239999999, 4.5841128), 4326) where cliente_id = 842;
-- 843: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.102762, 4.584201), 4326) where cliente_id = 843;
-- 845: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0955311, 4.5975369), 4326) where cliente_id = 845;
-- 846: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.102254, 4.5819494), 4326) where cliente_id = 846;
-- 849: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1121526, 4.5042988), 4326) where cliente_id = 849;
-- 850: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1127632, 4.5120688), 4326) where cliente_id = 850;
-- 851: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1127632, 4.5120688), 4326) where cliente_id = 851;
-- 854: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09920009999999, 4.5865068), 4326) where cliente_id = 854;
-- 855: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1044699, 4.5904699), 4326) where cliente_id = 855;
-- 857: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1613168, 4.643581), 4326) where cliente_id = 857;
-- 858: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.18743429999999, 4.6297576), 4326) where cliente_id = 858;
-- 859: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1198103, 4.5164284), 4326) where cliente_id = 859;
-- 860: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11703709999999, 4.5158365), 4326) where cliente_id = 860;
-- 861: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0918205, 4.5159425), 4326) where cliente_id = 861;
-- 862: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1107542, 4.5124694), 4326) where cliente_id = 862;
-- 863: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1146966, 4.5123665), 4326) where cliente_id = 863;
-- 864: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1135449, 4.510815), 4326) where cliente_id = 864;
-- 865: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1113249, 4.510765399999999), 4326) where cliente_id = 865;
-- 866: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.111649, 4.5107579), 4326) where cliente_id = 866;
-- 867: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1087931, 4.5006167), 4326) where cliente_id = 867;
-- 868: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.113714, 4.502719), 4326) where cliente_id = 868;
-- 869: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1114705, 4.500538199999999), 4326) where cliente_id = 869;
-- 870: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1122599, 4.5020934), 4326) where cliente_id = 870;
-- 871: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.112736, 4.502307), 4326) where cliente_id = 871;
-- 873: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0899908, 4.5950967), 4326) where cliente_id = 873;
-- 874: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.090008, 4.595039100000001), 4326) where cliente_id = 874;
-- 875: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14893930000001, 4.5486042), 4326) where cliente_id = 875;
-- 876: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1003408, 4.5047008), 4326) where cliente_id = 876;
-- 877: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.105131, 4.503356999999999), 4326) where cliente_id = 877;
-- 878: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1145227, 4.5097574), 4326) where cliente_id = 878;
-- 879: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0590967, 4.6840266), 4326) where cliente_id = 879;
-- 880: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.064392, 4.682201), 4326) where cliente_id = 880;
-- 881: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0646708, 4.681546900000001), 4326) where cliente_id = 881;
-- 882: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.06466209999999, 4.6813483), 4326) where cliente_id = 882;
-- 883: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.06519279999999, 4.6820344), 4326) where cliente_id = 883;
-- 884: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0642539, 4.6843118), 4326) where cliente_id = 884;
-- 885: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0648904, 4.6831302), 4326) where cliente_id = 885;
-- 886: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0655309, 4.686446399999999), 4326) where cliente_id = 886;
-- 887: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.06560329999999, 4.687311), 4326) where cliente_id = 887;
-- 888: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0653342, 4.6879599), 4326) where cliente_id = 888;
-- 889: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.065797, 4.688199399999999), 4326) where cliente_id = 889;
-- 890: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0481794, 4.6760096), 4326) where cliente_id = 890;
-- 891: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13498690000002, 4.6160404), 4326) where cliente_id = 891;
-- 892: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1338871, 4.6176395), 4326) where cliente_id = 892;
-- 893: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1305459, 4.6178344), 4326) where cliente_id = 893;
-- 894: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.130048, 4.616838), 4326) where cliente_id = 894;
-- 895: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1278238, 4.6182769), 4326) where cliente_id = 895;
-- 896: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1289134, 4.6212811), 4326) where cliente_id = 896;
-- 897: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12877069999999, 4.6217914), 4326) where cliente_id = 897;
-- 898: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13235089999999, 4.6233968), 4326) where cliente_id = 898;
-- 899: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1323309, 4.6237784), 4326) where cliente_id = 899;
-- 900: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13398099999999, 4.628191), 4326) where cliente_id = 900;
-- 901: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1364229, 4.631093), 4326) where cliente_id = 901;
-- 902: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12928939999999, 4.6313447), 4326) where cliente_id = 902;
-- 903: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1292732, 4.6332074), 4326) where cliente_id = 903;
-- 904: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12739359999999, 4.6334304), 4326) where cliente_id = 904;
-- 905: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.127825, 4.634351), 4326) where cliente_id = 905;
-- 906: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12788250000001, 4.6345227), 4326) where cliente_id = 906;
-- 907: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1301581, 4.6446312), 4326) where cliente_id = 907;
-- 908: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.123834, 4.574966), 4326) where cliente_id = 908;
-- 909: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0448873, 4.680212), 4326) where cliente_id = 909;
-- 910: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0486016, 4.68007), 4326) where cliente_id = 910;
-- 911: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.04935619999999, 4.681357500000001), 4326) where cliente_id = 911;
-- 912: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0494047, 4.6810827), 4326) where cliente_id = 912;
-- 913: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.05208429999999, 4.6762009), 4326) where cliente_id = 913;
-- 914: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0558533, 4.6755606), 4326) where cliente_id = 914;
-- 915: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.05359880000002, 4.673880599999999), 4326) where cliente_id = 915;
-- 916: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.050769, 4.6733209), 4326) where cliente_id = 916;
-- 917: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0488232, 4.6724796), 4326) where cliente_id = 917;
-- 918: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.06950300000001, 4.6502835), 4326) where cliente_id = 918;
-- 919: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0714605, 4.6505645), 4326) where cliente_id = 919;
-- 920: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.073118, 4.6491333), 4326) where cliente_id = 920;
-- 921: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07207199999999, 4.6449473), 4326) where cliente_id = 921;
-- 922: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0668261, 4.6443075), 4326) where cliente_id = 922;
-- 923: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0646696, 4.6469248), 4326) where cliente_id = 923;
-- 924: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0703794, 4.6476902), 4326) where cliente_id = 924;
-- 925: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.115765, 4.536829), 4326) where cliente_id = 925;
-- 926: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0629086, 4.652170799999999), 4326) where cliente_id = 926;
-- 928: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1562079, 4.5874144), 4326) where cliente_id = 928;
-- 929: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13558499999999, 4.609859), 4326) where cliente_id = 929;
-- 930: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1529075, 4.606133499999999), 4326) where cliente_id = 930;
-- 934: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1484466, 4.6186112), 4326) where cliente_id = 934;
-- 935: GEOMETRIC_CENTER — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0777969, 4.5809318), 4326) where cliente_id = 935;
-- 936: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.152873, 4.6186333), 4326) where cliente_id = 936;
-- 937: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.15255429999999, 4.6202118), 4326) where cliente_id = 937;
-- 938: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14804889999999, 4.6200956), 4326) where cliente_id = 938;
-- 939: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1470211, 4.624325499999999), 4326) where cliente_id = 939;
-- 940: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.147052, 4.624558), 4326) where cliente_id = 940;
-- 941: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14744329999999, 4.624865), 4326) where cliente_id = 941;
-- 942: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1549795, 4.6216511), 4326) where cliente_id = 942;
-- 943: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1577374, 4.6234364), 4326) where cliente_id = 943;
-- 944: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.161101, 4.6197371), 4326) where cliente_id = 944;
-- 945: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1630364, 4.6187733), 4326) where cliente_id = 945;
-- 946: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0701924, 4.6682257), 4326) where cliente_id = 946;
-- 947: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0691978, 4.6713695), 4326) where cliente_id = 947;
-- 948: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0665374, 4.6696937), 4326) where cliente_id = 948;
-- 949: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.06514039999999, 4.6701592), 4326) where cliente_id = 949;
-- 950: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0651716, 4.6689602), 4326) where cliente_id = 950;
-- 951: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0639889, 4.6681992), 4326) where cliente_id = 951;
-- 952: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.065263, 4.6656926), 4326) where cliente_id = 952;
-- 953: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0659726, 4.662478699999999), 4326) where cliente_id = 953;
-- 955: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0759224, 4.667465099999999), 4326) where cliente_id = 955;
-- 956: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0627228, 4.6583101), 4326) where cliente_id = 956;
-- 957: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1078264, 4.657233), 4326) where cliente_id = 957;
-- 958: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0345378, 4.7643795), 4326) where cliente_id = 958;
-- 959: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0349154, 4.7648985), 4326) where cliente_id = 959;
-- 960: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0377278, 4.7644816), 4326) where cliente_id = 960;
-- 961: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0372222, 4.7619415), 4326) where cliente_id = 961;
-- 962: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0441476, 4.7437311), 4326) where cliente_id = 962;
-- 963: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0443865, 4.7412547), 4326) where cliente_id = 963;
-- 964: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0382056, 4.7398735), 4326) where cliente_id = 964;
-- 965: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.032189, 4.741751), 4326) where cliente_id = 965;
-- 966: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0358092, 4.7301853), 4326) where cliente_id = 966;
-- 967: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0453402, 4.731567099999999), 4326) where cliente_id = 967;
-- 968: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1375291, 4.6552329), 4326) where cliente_id = 968;
-- 969: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14066799999999, 4.651231), 4326) where cliente_id = 969;
-- 970: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14054229999999, 4.6510345), 4326) where cliente_id = 970;
-- 971: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.140667, 4.6499944), 4326) where cliente_id = 971;
-- 972: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1392906, 4.6500789), 4326) where cliente_id = 972;
-- 973: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1371837, 4.6434736), 4326) where cliente_id = 973;
-- 974: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1404692, 4.6411368), 4326) where cliente_id = 974;
-- 975: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1481848, 4.6437225), 4326) where cliente_id = 975;
-- 976: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.15111999999999, 4.634097), 4326) where cliente_id = 976;
-- 977: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13891749999999, 4.634014), 4326) where cliente_id = 977;
-- 978: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14557099999999, 4.6265136), 4326) where cliente_id = 978;
-- 979: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1462122, 4.6274114), 4326) where cliente_id = 979;
-- 980: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1483393, 4.6260904), 4326) where cliente_id = 980;
-- 981: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.16667009999999, 4.6240463), 4326) where cliente_id = 981;
-- 982: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1676974, 4.6247715), 4326) where cliente_id = 982;
-- 983: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.174999, 4.619914), 4326) where cliente_id = 983;
-- 984: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.15061, 4.60318), 4326) where cliente_id = 984;
-- 985: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1221589, 4.597551900000001), 4326) where cliente_id = 985;
-- 986: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1226801, 4.5983475), 4326) where cliente_id = 986;
-- 987: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1238769, 4.59907), 4326) where cliente_id = 987;
-- 988: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1284203, 4.5992872), 4326) where cliente_id = 988;
-- 989: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1281403, 4.6050528), 4326) where cliente_id = 989;
-- 991: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13126059999999, 4.6043438), 4326) where cliente_id = 991;
-- 992: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13307309999999, 4.6025162), 4326) where cliente_id = 992;
-- 993: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1331264, 4.5998372), 4326) where cliente_id = 993;
-- 994: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1344309, 4.6003707), 4326) where cliente_id = 994;
-- 995: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13437929999999, 4.6004533), 4326) where cliente_id = 995;
-- 996: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.136532, 4.5983014), 4326) where cliente_id = 996;
-- 997: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13583299999999, 4.604709), 4326) where cliente_id = 997;
-- 998: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1376442, 4.6019109), 4326) where cliente_id = 998;
-- 999: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13991399999999, 4.603479999999999), 4326) where cliente_id = 999;
-- 1000: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.141609, 4.596509999999999), 4326) where cliente_id = 1000;
-- 1001: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1373512, 4.5952125), 4326) where cliente_id = 1001;
-- 1002: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0564523, 4.6671955), 4326) where cliente_id = 1002;
-- 1003: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.056724, 4.6666953), 4326) where cliente_id = 1003;
-- 1004: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0572518, 4.6658177), 4326) where cliente_id = 1004;
-- 1005: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0591965, 4.6623886), 4326) where cliente_id = 1005;
-- 1006: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.06000759999999, 4.6622995), 4326) where cliente_id = 1006;
-- 1007: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.060047, 4.6618255), 4326) where cliente_id = 1007;
-- 1009: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.078654, 4.6168561), 4326) where cliente_id = 1009;
-- 1010: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0749123, 4.639724999999999), 4326) where cliente_id = 1010;
-- 1011: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07550350000001, 4.6398557), 4326) where cliente_id = 1011;
-- 1012: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.075991, 4.6401341), 4326) where cliente_id = 1012;
-- 1013: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07654699999999, 4.6393021), 4326) where cliente_id = 1013;
-- 1014: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0748019, 4.6379416), 4326) where cliente_id = 1014;
-- 1015: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07498369999999, 4.6365893), 4326) where cliente_id = 1015;
-- 1016: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.071007, 4.6510977), 4326) where cliente_id = 1016;
-- 1017: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0643941, 4.6531036), 4326) where cliente_id = 1017;
-- 1018: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0642548, 4.6531123), 4326) where cliente_id = 1018;
-- 1020: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0658878, 4.6564877), 4326) where cliente_id = 1020;
-- 1021: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0666765, 4.6568116), 4326) where cliente_id = 1021;
-- 1022: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0667373, 4.657144400000001), 4326) where cliente_id = 1022;
-- 1023: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.06679679999999, 4.6571821), 4326) where cliente_id = 1023;
-- 1024: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0675779, 4.6574175), 4326) where cliente_id = 1024;
-- 1025: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0677911, 4.6578271), 4326) where cliente_id = 1025;
-- 1026: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.070387, 4.655544), 4326) where cliente_id = 1026;
-- 1027: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0706932, 4.6570562), 4326) where cliente_id = 1027;
-- 1028: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07009649999999, 4.659158199999999), 4326) where cliente_id = 1028;
-- 1029: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0705881, 4.659578499999999), 4326) where cliente_id = 1029;
-- 1030: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0709597, 4.6598498), 4326) where cliente_id = 1030;
-- 1031: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0721641, 4.6607046), 4326) where cliente_id = 1031;
-- 1032: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07286979999999, 4.6614901), 4326) where cliente_id = 1032;
-- 1033: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0739433, 4.6619608), 4326) where cliente_id = 1033;
-- 1034: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11533349999999, 4.6404033), 4326) where cliente_id = 1034;
-- 1035: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0784355, 4.6598897), 4326) where cliente_id = 1035;
-- 1036: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11624599999999, 4.6269832), 4326) where cliente_id = 1036;
-- 1037: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1023277, 4.7134654), 4326) where cliente_id = 1037;
-- 1038: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0417109, 4.7441873), 4326) where cliente_id = 1038;
-- 1039: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.04183619999999, 4.7442242), 4326) where cliente_id = 1039;
-- 1040: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.04578579999999, 4.741577599999999), 4326) where cliente_id = 1040;
-- 1041: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0457295, 4.7415341), 4326) where cliente_id = 1041;
-- 1042: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.04124879999999, 4.7405326), 4326) where cliente_id = 1042;
-- 1043: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.04060799999999, 4.742367), 4326) where cliente_id = 1043;
-- 1044: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0317415, 4.7419897), 4326) where cliente_id = 1044;
-- 1045: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0463405, 4.7210601), 4326) where cliente_id = 1045;
-- 1046: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.02530399999999, 4.731914), 4326) where cliente_id = 1046;
-- 1047: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.02635149999999, 4.7324519), 4326) where cliente_id = 1047;
-- 1048: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.029777, 4.733555), 4326) where cliente_id = 1048;
-- 1049: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0326149, 4.69452), 4326) where cliente_id = 1049;
-- 1050: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.146956, 4.64469), 4326) where cliente_id = 1050;
-- 1051: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14664739999999, 4.644222), 4326) where cliente_id = 1051;
-- 1052: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.145684, 4.643822), 4326) where cliente_id = 1052;
-- 1053: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1444125, 4.6462179), 4326) where cliente_id = 1053;
-- 1054: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1402061, 4.640825), 4326) where cliente_id = 1054;
-- 1055: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13643309999999, 4.6400874), 4326) where cliente_id = 1055;
-- 1056: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1412177, 4.6467309), 4326) where cliente_id = 1056;
-- 1057: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1392572, 4.651316599999999), 4326) where cliente_id = 1057;
-- 1058: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1387414, 4.6516994), 4326) where cliente_id = 1058;
-- 1059: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1388972, 4.652404), 4326) where cliente_id = 1059;
-- 1060: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13756579999999, 4.6521356), 4326) where cliente_id = 1060;
-- 1061: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1377679, 4.653381299999999), 4326) where cliente_id = 1061;
-- 1064: ROOFTOP — se movio 2.3 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0245731, 4.7568114), 4326) where cliente_id = 1064;
-- 1065: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.02725579999999, 4.7374939), 4326) where cliente_id = 1065;
-- 1066: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0271868, 4.737632), 4326) where cliente_id = 1066;
-- 1068: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0297776, 4.7333422), 4326) where cliente_id = 1068;
-- 1069: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.05270639999999, 4.705187899999999), 4326) where cliente_id = 1069;
-- 1070: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0423926, 4.6988984), 4326) where cliente_id = 1070;
-- 1071: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0419781, 4.6985889), 4326) where cliente_id = 1071;
-- 1072: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0450639, 4.6918096), 4326) where cliente_id = 1072;
-- 1074: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0241708, 4.7374071), 4326) where cliente_id = 1074;
-- 1075: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0248045, 4.737301299999999), 4326) where cliente_id = 1075;
-- 1076: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.04616, 4.7493551), 4326) where cliente_id = 1076;
-- 1077: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.02667129999999, 4.7602079), 4326) where cliente_id = 1077;
-- 1078: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0708578, 4.6736306), 4326) where cliente_id = 1078;
-- 1079: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.072423, 4.672212), 4326) where cliente_id = 1079;
-- 1080: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0739875, 4.6736002), 4326) where cliente_id = 1080;
-- 1081: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.074572, 4.672353999999999), 4326) where cliente_id = 1081;
-- 1082: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0733348, 4.6697541), 4326) where cliente_id = 1082;
-- 1083: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07428999999999, 4.667663999999999), 4326) where cliente_id = 1083;
-- 1084: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0745495, 4.6683544), 4326) where cliente_id = 1084;
-- 1085: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07613400000001, 4.6697995), 4326) where cliente_id = 1085;
-- 1086: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0753385, 4.670596700000001), 4326) where cliente_id = 1086;
-- 1087: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0757531, 4.6711082), 4326) where cliente_id = 1087;
-- 1088: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.078915, 4.671772000000001), 4326) where cliente_id = 1088;
-- 1089: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08040799999999, 4.6696382), 4326) where cliente_id = 1089;
-- 1090: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.083665, 4.676429), 4326) where cliente_id = 1090;
-- 1091: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07929639999999, 4.6797263), 4326) where cliente_id = 1091;
-- 1092: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0789681, 4.6795525), 4326) where cliente_id = 1092;
-- 1093: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.078856, 4.679386099999999), 4326) where cliente_id = 1093;
-- 1094: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0766263, 4.6978864), 4326) where cliente_id = 1094;
-- 1095: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0733183, 4.6985411), 4326) where cliente_id = 1095;
-- 1096: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07450279999999, 4.6962304), 4326) where cliente_id = 1096;
-- 1097: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.074117, 4.6952588), 4326) where cliente_id = 1097;
-- 1098: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0708789, 4.6892286), 4326) where cliente_id = 1098;
-- 1099: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.06537469999999, 4.6944577), 4326) where cliente_id = 1099;
-- 1100: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0626039, 4.691333), 4326) where cliente_id = 1100;
-- 1101: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.06219899999999, 4.694823), 4326) where cliente_id = 1101;
-- 1102: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0502796, 4.7312891), 4326) where cliente_id = 1102;
-- 1103: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0525614, 4.7278834), 4326) where cliente_id = 1103;
-- 1104: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0513596, 4.7264623), 4326) where cliente_id = 1104;
-- 1105: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0528609, 4.725067), 4326) where cliente_id = 1105;
-- 1106: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0553042, 4.7245897), 4326) where cliente_id = 1106;
-- 1107: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.055358, 4.7246098), 4326) where cliente_id = 1107;
-- 1108: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0519606, 4.7234934), 4326) where cliente_id = 1108;
-- 1109: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1250076, 4.7439291), 4326) where cliente_id = 1109;
-- 1110: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0509649, 4.7222005), 4326) where cliente_id = 1110;
-- 1111: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0537466, 4.7187016), 4326) where cliente_id = 1111;
-- 1112: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0531507, 4.7157465), 4326) where cliente_id = 1112;
-- 1113: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.053544, 4.715878), 4326) where cliente_id = 1113;
-- 1114: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.05468379999999, 4.715942699999999), 4326) where cliente_id = 1114;
-- 1115: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0548336, 4.715897399999999), 4326) where cliente_id = 1115;
-- 1116: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0567746, 4.7155985), 4326) where cliente_id = 1116;
-- 1117: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.058932, 4.7163482), 4326) where cliente_id = 1117;
-- 1118: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0598926, 4.7161639), 4326) where cliente_id = 1118;
-- 1119: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1013451, 4.683815699999999), 4326) where cliente_id = 1119;
-- 1121: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0947398, 4.6790951), 4326) where cliente_id = 1121;
-- 1122: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0935184, 4.680673899999999), 4326) where cliente_id = 1122;
-- 1123: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0940318, 4.6799706), 4326) where cliente_id = 1123;
-- 1124: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0942984, 4.6795418), 4326) where cliente_id = 1124;
-- 1125: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09736079999999, 4.6808169), 4326) where cliente_id = 1125;
-- 1126: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09625489999999, 4.6768895), 4326) where cliente_id = 1126;
-- 1127: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0970629, 4.676180599999999), 4326) where cliente_id = 1127;
-- 1128: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0973815, 4.675343799999999), 4326) where cliente_id = 1128;
-- 1129: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.19468599999999, 4.6027889), 4326) where cliente_id = 1129;
-- 1130: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09366519999999, 4.673881499999999), 4326) where cliente_id = 1130;
-- 1131: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08981899999999, 4.679425), 4326) where cliente_id = 1131;
-- 1132: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.087711, 4.6790386), 4326) where cliente_id = 1132;
-- 1133: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.086118, 4.680616), 4326) where cliente_id = 1133;
-- 1134: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0908881, 4.686837), 4326) where cliente_id = 1134;
-- 1135: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0908021, 4.6884158), 4326) where cliente_id = 1135;
-- 1136: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11916099999999, 4.712707), 4326) where cliente_id = 1136;
-- 1137: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.119062, 4.7128249), 4326) where cliente_id = 1137;
-- 1138: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11934529999999, 4.7150842), 4326) where cliente_id = 1138;
-- 1139: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1154893, 4.716963199999999), 4326) where cliente_id = 1139;
-- 1140: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11540339999999, 4.716627799999999), 4326) where cliente_id = 1140;
-- 1141: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1117107, 4.7165412), 4326) where cliente_id = 1141;
-- 1142: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1102701, 4.7176467), 4326) where cliente_id = 1142;
-- 1143: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1113039, 4.7229793), 4326) where cliente_id = 1143;
-- 1144: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1169046, 4.7220967), 4326) where cliente_id = 1144;
-- 1145: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1220209, 4.719558500000001), 4326) where cliente_id = 1145;
-- 1146: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0919116, 4.5869618), 4326) where cliente_id = 1146;
-- 1147: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1211324, 4.7197311), 4326) where cliente_id = 1147;
-- 1148: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.123688, 4.71652), 4326) where cliente_id = 1148;
-- 1149: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1240633, 4.7158909), 4326) where cliente_id = 1149;
-- 1150: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12653999999999, 4.713861), 4326) where cliente_id = 1150;
-- 1151: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1268922, 4.7144699), 4326) where cliente_id = 1151;
-- 1152: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1308713, 4.7199594), 4326) where cliente_id = 1152;
-- 1153: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.115993, 4.68914), 4326) where cliente_id = 1153;
-- 1154: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0983559, 4.7065032), 4326) where cliente_id = 1154;
-- 1155: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09770979999999, 4.7071605), 4326) where cliente_id = 1155;
-- 1156: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0991307, 4.7103876), 4326) where cliente_id = 1156;
-- 1157: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09861959999999, 4.713562599999999), 4326) where cliente_id = 1157;
-- 1158: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1029234, 4.7127588), 4326) where cliente_id = 1158;
-- 1159: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10290189999999, 4.7124656), 4326) where cliente_id = 1159;
-- 1160: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10460309999999, 4.707799899999999), 4326) where cliente_id = 1160;
-- 1161: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1046992, 4.707900899999999), 4326) where cliente_id = 1161;
-- 1162: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10804089999999, 4.705798199999999), 4326) where cliente_id = 1162;
-- 1163: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10576809999999, 4.705483399999999), 4326) where cliente_id = 1163;
-- 1164: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1047933, 4.7051459), 4326) where cliente_id = 1164;
-- 1165: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11291580000001, 4.6879528), 4326) where cliente_id = 1165;
-- 1166: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.108902, 4.690593), 4326) where cliente_id = 1166;
-- 1167: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10770839999999, 4.6889827), 4326) where cliente_id = 1167;
-- 1168: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1015288, 4.6921514), 4326) where cliente_id = 1168;
-- 1169: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.102041, 4.692568), 4326) where cliente_id = 1169;
-- 1170: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1027589, 4.6927009), 4326) where cliente_id = 1170;
-- 1171: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1043913, 4.6944381), 4326) where cliente_id = 1171;
-- 1172: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.103453, 4.697693999999999), 4326) where cliente_id = 1172;
-- 1173: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.104, 4.6991534), 4326) where cliente_id = 1173;
-- 1174: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10376819999999, 4.699752699999999), 4326) where cliente_id = 1174;
-- 1175: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10916759999999, 4.7009266), 4326) where cliente_id = 1175;
-- 1176: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1108536, 4.7038091), 4326) where cliente_id = 1176;
-- 1177: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08592560000001, 4.7515579), 4326) where cliente_id = 1177;
-- 1178: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08713759999999, 4.752545), 4326) where cliente_id = 1178;
-- 1179: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0875916, 4.7524222), 4326) where cliente_id = 1179;
-- 1180: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0925355, 4.7502023), 4326) where cliente_id = 1180;
-- 1181: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0932607, 4.750871699999999), 4326) where cliente_id = 1181;
-- 1182: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0979887, 4.7524219), 4326) where cliente_id = 1182;
-- 1183: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1002504, 4.753937), 4326) where cliente_id = 1183;
-- 1184: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.100279, 4.754185), 4326) where cliente_id = 1184;
-- 1185: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.100928, 4.756464999999999), 4326) where cliente_id = 1185;
-- 1186: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.099277, 4.756457999999999), 4326) where cliente_id = 1186;
-- 1187: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.099941, 4.7580859), 4326) where cliente_id = 1187;
-- 1188: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.079427, 4.6057703), 4326) where cliente_id = 1188;
-- 1189: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0980664, 4.7578181), 4326) where cliente_id = 1189;
-- 1190: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0970843, 4.7559843), 4326) where cliente_id = 1190;
-- 1191: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0962881, 4.755262), 4326) where cliente_id = 1191;
-- 1192: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0957216, 4.754632099999999), 4326) where cliente_id = 1192;
-- 1193: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0924002, 4.755685499999999), 4326) where cliente_id = 1193;
-- 1194: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.06493150000001, 4.7169523), 4326) where cliente_id = 1194;
-- 1195: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.06659119999999, 4.72275), 4326) where cliente_id = 1195;
-- 1196: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0698103, 4.7233296), 4326) where cliente_id = 1196;
-- 1197: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07117110000002, 4.7217311), 4326) where cliente_id = 1197;
-- 1198: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0711991, 4.7198465), 4326) where cliente_id = 1198;
-- 1199: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0719376, 4.7194292), 4326) where cliente_id = 1199;
-- 1200: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.06969289999999, 4.7206079), 4326) where cliente_id = 1200;
-- 1201: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0728252, 4.7131937), 4326) where cliente_id = 1201;
-- 1202: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.074052, 4.7109439), 4326) where cliente_id = 1202;
-- 1203: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1300237, 4.701656), 4326) where cliente_id = 1203;
-- 1204: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1260934, 4.6992658), 4326) where cliente_id = 1204;
-- 1205: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.129273, 4.69916), 4326) where cliente_id = 1205;
-- 1206: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12880229999999, 4.698100999999999), 4326) where cliente_id = 1206;
-- 1207: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12786129999999, 4.6984553), 4326) where cliente_id = 1207;
-- 1208: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12788019999999, 4.6993754), 4326) where cliente_id = 1208;
-- 1209: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1259968, 4.698225499999999), 4326) where cliente_id = 1209;
-- 1210: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.125604, 4.6987101), 4326) where cliente_id = 1210;
-- 1211: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1172263, 4.6970439), 4326) where cliente_id = 1211;
-- 1212: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.114184, 4.701654), 4326) where cliente_id = 1212;
-- 1213: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1150945, 4.7028494), 4326) where cliente_id = 1213;
-- 1214: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11717399999999, 4.7042115), 4326) where cliente_id = 1214;
-- 1215: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1176894, 4.7039164), 4326) where cliente_id = 1215;
-- 1216: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.118057, 4.7076425), 4326) where cliente_id = 1216;
-- 1217: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1177577, 4.708794699999999), 4326) where cliente_id = 1217;
-- 1218: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11569, 4.710931), 4326) where cliente_id = 1218;
-- 1219: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.120454, 4.7528047), 4326) where cliente_id = 1219;
-- 1220: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11465319999999, 4.757645399999999), 4326) where cliente_id = 1220;
-- 1221: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10570919999999, 4.7593728), 4326) where cliente_id = 1221;
-- 1222: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.107111, 4.7546609), 4326) where cliente_id = 1222;
-- 1224: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1135826, 4.7517173), 4326) where cliente_id = 1224;
-- 1226: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.113041, 4.75022), 4326) where cliente_id = 1226;
-- 1227: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1096239, 4.7487317), 4326) where cliente_id = 1227;
-- 1228: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1100637, 4.742552), 4326) where cliente_id = 1228;
-- 1229: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11275599999999, 4.7425476), 4326) where cliente_id = 1229;
-- 1230: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1143029, 4.7470083), 4326) where cliente_id = 1230;
-- 1231: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.116889, 4.745181), 4326) where cliente_id = 1231;
-- 1232: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1184177, 4.7473513), 4326) where cliente_id = 1232;
-- 1233: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1243011, 4.7420741), 4326) where cliente_id = 1233;
-- 1234: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1262507, 4.741639), 4326) where cliente_id = 1234;
-- 1235: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1268915, 4.741448200000001), 4326) where cliente_id = 1235;
-- 1236: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.127016, 4.743352), 4326) where cliente_id = 1236;
-- 1237: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.047375, 4.750323), 4326) where cliente_id = 1237;
-- 1238: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.04775169999999, 4.7499041), 4326) where cliente_id = 1238;
-- 1239: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.047747, 4.749787), 4326) where cliente_id = 1239;
-- 1240: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0503323, 4.7505337), 4326) where cliente_id = 1240;
-- 1241: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0536912, 4.7492104), 4326) where cliente_id = 1241;
-- 1242: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0537974, 4.7494363), 4326) where cliente_id = 1242;
-- 1243: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.05450669999999, 4.7540114), 4326) where cliente_id = 1243;
-- 1244: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0541207, 4.756749999999999), 4326) where cliente_id = 1244;
-- 1245: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.05297329999999, 4.756469099999999), 4326) where cliente_id = 1245;
-- 1246: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0506651, 4.7589798), 4326) where cliente_id = 1246;
-- 1247: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.04827999999999, 4.757935), 4326) where cliente_id = 1247;
-- 1248: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.050996, 4.765264999999999), 4326) where cliente_id = 1248;
-- 1249: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0958522, 4.740864), 4326) where cliente_id = 1249;
-- 1250: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10112099999999, 4.74285), 4326) where cliente_id = 1250;
-- 1251: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0945706, 4.7401347), 4326) where cliente_id = 1251;
-- 1252: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.094184, 4.740239), 4326) where cliente_id = 1252;
-- 1253: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.093453, 4.743077), 4326) where cliente_id = 1253;
-- 1254: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0968127, 4.7443304), 4326) where cliente_id = 1254;
-- 1255: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1002579, 4.744549), 4326) where cliente_id = 1255;
-- 1256: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10020209999999, 4.742060899999999), 4326) where cliente_id = 1256;
-- 1257: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09933699999999, 4.7418437), 4326) where cliente_id = 1257;
-- 1258: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0987349, 4.7415937), 4326) where cliente_id = 1258;
-- 1259: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0980122, 4.741161200000001), 4326) where cliente_id = 1259;
-- 1260: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10141390000001, 4.7362231), 4326) where cliente_id = 1260;
-- 1261: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1072089, 4.731519599999999), 4326) where cliente_id = 1261;
-- 1262: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10927149999999, 4.734015299999999), 4326) where cliente_id = 1262;
-- 1263: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0942137, 4.6731751), 4326) where cliente_id = 1263;
-- 1264: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0996911, 4.672083199999999), 4326) where cliente_id = 1264;
-- 1265: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.099806, 4.672048000000001), 4326) where cliente_id = 1265;
-- 1266: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0989463, 4.6760109), 4326) where cliente_id = 1266;
-- 1267: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1012925, 4.676234500000001), 4326) where cliente_id = 1267;
-- 1268: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1085317, 4.6763089), 4326) where cliente_id = 1268;
-- 1269: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1092681, 4.6757521), 4326) where cliente_id = 1269;
-- 1270: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10886030000002, 4.674145), 4326) where cliente_id = 1270;
-- 1271: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11033259999999, 4.6719826), 4326) where cliente_id = 1271;
-- 1272: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1118425, 4.678097200000001), 4326) where cliente_id = 1272;
-- 1273: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09248590000001, 4.705471), 4326) where cliente_id = 1273;
-- 1274: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0898677, 4.7037776), 4326) where cliente_id = 1274;
-- 1275: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0909959, 4.7009994), 4326) where cliente_id = 1275;
-- 1276: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09027259999999, 4.7010499), 4326) where cliente_id = 1276;
-- 1277: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.142726, 4.7096531), 4326) where cliente_id = 1277;
-- 1278: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1414284, 4.7141323), 4326) where cliente_id = 1278;
-- 1279: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1392556, 4.711780699999999), 4326) where cliente_id = 1279;
-- 1280: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1363475, 4.711267200000001), 4326) where cliente_id = 1280;
-- 1281: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13385079999999, 4.7046363), 4326) where cliente_id = 1281;
-- 1282: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13373299999999, 4.704816), 4326) where cliente_id = 1282;
-- 1283: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1328309, 4.7063973), 4326) where cliente_id = 1283;
-- 1284: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1312567, 4.7066693), 4326) where cliente_id = 1284;
-- 1285: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1297803, 4.7083161), 4326) where cliente_id = 1285;
-- 1286: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1261773, 4.708296499999999), 4326) where cliente_id = 1286;
-- 1287: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12707, 4.70688), 4326) where cliente_id = 1287;
-- 1288: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1271137, 4.706703), 4326) where cliente_id = 1288;
-- 1289: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1268626, 4.7059538), 4326) where cliente_id = 1289;
-- 1290: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1265945, 4.7058392), 4326) where cliente_id = 1290;
-- 1291: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1280244, 4.7049892), 4326) where cliente_id = 1291;
-- 1292: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.126802, 4.703916), 4326) where cliente_id = 1292;
-- 1293: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0898283, 4.7321462), 4326) where cliente_id = 1293;
-- 1294: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0893507, 4.7262691), 4326) where cliente_id = 1294;
-- 1295: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08910399999999, 4.724086000000001), 4326) where cliente_id = 1295;
-- 1296: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0862448, 4.721997099999999), 4326) where cliente_id = 1296;
-- 1297: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0854126, 4.7218429), 4326) where cliente_id = 1297;
-- 1298: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0889699, 4.718585), 4326) where cliente_id = 1298;
-- 1299: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0895745, 4.7193955), 4326) where cliente_id = 1299;
-- 1301: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09642099999999, 4.724156), 4326) where cliente_id = 1301;
-- 1302: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09647199999999, 4.725888299999999), 4326) where cliente_id = 1302;
-- 1303: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.075864, 4.738939999999999), 4326) where cliente_id = 1303;
-- 1304: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0736703, 4.7391947), 4326) where cliente_id = 1304;
-- 1305: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.068688, 4.737724699999999), 4326) where cliente_id = 1305;
-- 1306: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0682872, 4.737899), 4326) where cliente_id = 1306;
-- 1307: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.062738, 4.743697), 4326) where cliente_id = 1307;
-- 1308: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.063548, 4.74442), 4326) where cliente_id = 1308;
-- 1309: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.062832, 4.7461793), 4326) where cliente_id = 1309;
-- 1310: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.06370989999999, 4.7501621), 4326) where cliente_id = 1310;
-- 1311: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.05697769999999, 4.7444136), 4326) where cliente_id = 1311;
-- 1312: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0579202, 4.7435002), 4326) where cliente_id = 1312;
-- 1313: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.058069, 4.7422645), 4326) where cliente_id = 1313;
-- 1314: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.05922489999999, 4.742424499999999), 4326) where cliente_id = 1314;
-- 1315: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0587532, 4.7122111), 4326) where cliente_id = 1315;
-- 1316: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07596099999999, 4.698472), 4326) where cliente_id = 1316;
-- 1317: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.05634909999999, 4.698529499999999), 4326) where cliente_id = 1317;
-- 1318: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.059021, 4.7037509), 4326) where cliente_id = 1318;
-- 1319: GEOMETRIC_CENTER — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0777969, 4.5809318), 4326) where cliente_id = 1319;
-- 1320: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12871129999999, 4.6017908), 4326) where cliente_id = 1320;
-- 1321: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1407296, 4.6040187), 4326) where cliente_id = 1321;
-- 1322: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1539978, 4.6045582), 4326) where cliente_id = 1322;
-- 1323: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.15143040000001, 4.6035475), 4326) where cliente_id = 1323;
-- 1324: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1518073, 4.603682099999999), 4326) where cliente_id = 1324;
-- 1325: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.15569599999999, 4.606493), 4326) where cliente_id = 1325;
-- 1326: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.146033, 4.629468999999999), 4326) where cliente_id = 1326;
-- 1327: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1595261, 4.6149122), 4326) where cliente_id = 1327;
-- 1328: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1590251, 4.6147046), 4326) where cliente_id = 1328;
-- 1329: ROOFTOP — se movio 8.7 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14664499999999, 4.611213999999999), 4326) where cliente_id = 1329;
-- 1330: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1442287, 4.6118788), 4326) where cliente_id = 1330;
-- 1331: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1386586, 4.612528), 4326) where cliente_id = 1331;
-- 1332: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1338871, 4.6176395), 4326) where cliente_id = 1332;
-- 1333: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1299526, 4.6169261), 4326) where cliente_id = 1333;
-- 1335: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10056949999999, 4.564582400000001), 4326) where cliente_id = 1335;
-- 1336: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.129414, 4.607868), 4326) where cliente_id = 1336;
-- 1337: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.129977, 4.607165), 4326) where cliente_id = 1337;
-- 1338: GEOMETRIC_CENTER — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0777969, 4.5809318), 4326) where cliente_id = 1338;
-- 1339: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.123621, 4.599959999999999), 4326) where cliente_id = 1339;
-- 1340: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12854, 4.623931), 4326) where cliente_id = 1340;
-- 1341: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13767210000002, 4.6206784), 4326) where cliente_id = 1341;
-- 1342: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1417295, 4.6144824), 4326) where cliente_id = 1342;
-- 1343: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.146333, 4.6088637), 4326) where cliente_id = 1343;
-- 1344: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1498545, 4.6152765), 4326) where cliente_id = 1344;
-- 1345: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.147375, 4.6057652), 4326) where cliente_id = 1345;
-- 1346: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1471372, 4.5964428), 4326) where cliente_id = 1346;
-- 1347: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1317071, 4.627326600000001), 4326) where cliente_id = 1347;
-- 1348: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12674919999999, 4.6133172), 4326) where cliente_id = 1348;
-- 1349: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1260736, 4.6207582), 4326) where cliente_id = 1349;
-- 1350: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.131958, 4.607028), 4326) where cliente_id = 1350;
-- 1351: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1377397, 4.6017683), 4326) where cliente_id = 1351;
-- 1352: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.118983, 4.646827), 4326) where cliente_id = 1352;
-- 1353: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1499546, 4.6148361), 4326) where cliente_id = 1353;
-- 1354: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1424258, 4.5962991), 4326) where cliente_id = 1354;
-- 1355: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1327833, 4.6028218), 4326) where cliente_id = 1355;
-- 1356: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0696182, 4.5936879), 4326) where cliente_id = 1356;
-- 1357: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1319214, 4.604168899999999), 4326) where cliente_id = 1357;
-- 1358: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0968357, 4.5597273), 4326) where cliente_id = 1358;
-- 1359: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1403328, 4.6506072), 4326) where cliente_id = 1359;
-- 1360: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13613459999999, 4.6540201), 4326) where cliente_id = 1360;
-- 1361: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1641862, 4.646317), 4326) where cliente_id = 1361;
-- 1362: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.15088159999999, 4.6279088), 4326) where cliente_id = 1362;
-- 1363: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.15260549999999, 4.623594199999999), 4326) where cliente_id = 1363;
-- 1364: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.15086, 4.634644), 4326) where cliente_id = 1364;
-- 1365: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1481407, 4.6448737), 4326) where cliente_id = 1365;
-- 1367: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1387319, 4.6366529), 4326) where cliente_id = 1367;
-- 1368: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1396171, 4.636432699999999), 4326) where cliente_id = 1368;
-- 1369: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.02538899999999, 4.729965), 4326) where cliente_id = 1369;
-- 1370: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14038099999999, 4.654815399999999), 4326) where cliente_id = 1370;
-- 1371: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1026538, 4.6048403), 4326) where cliente_id = 1371;
-- 1372: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10481440000001, 4.606433099999999), 4326) where cliente_id = 1372;
-- 1373: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1089246, 4.609972), 4326) where cliente_id = 1373;
-- 1374: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11991379999999, 4.634392099999999), 4326) where cliente_id = 1374;
-- 1375: GEOMETRIC_CENTER — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0777969, 4.5809318), 4326) where cliente_id = 1375;
-- 1376: GEOMETRIC_CENTER — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0777969, 4.5809318), 4326) where cliente_id = 1376;
-- 1377: GEOMETRIC_CENTER — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0777969, 4.5809318), 4326) where cliente_id = 1377;
-- 1378: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11943470000001, 4.635381), 4326) where cliente_id = 1378;
-- 1379: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.119275, 4.6356792), 4326) where cliente_id = 1379;
-- 1380: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.102701, 4.601286), 4326) where cliente_id = 1380;
-- 1381: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.105205, 4.601876), 4326) where cliente_id = 1381;
-- 1382: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10890730000001, 4.6045301), 4326) where cliente_id = 1382;
-- 1383: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0934245, 4.610522), 4326) where cliente_id = 1383;
-- 1384: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09034539999999, 4.6105491), 4326) where cliente_id = 1384;
-- 1385: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0870523, 4.6102646), 4326) where cliente_id = 1385;
-- 1386: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08785499999999, 4.610307), 4326) where cliente_id = 1386;
-- 1387: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0959645, 4.6198606), 4326) where cliente_id = 1387;
-- 1388: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1087903, 4.6311894), 4326) where cliente_id = 1388;
-- 1389: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10896699999999, 4.631442), 4326) where cliente_id = 1389;
-- 1390: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1073117, 4.631329), 4326) where cliente_id = 1390;
-- 1391: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1209317, 4.6150212), 4326) where cliente_id = 1391;
-- 1392: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1133862, 4.6108537), 4326) where cliente_id = 1392;
-- 1393: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0781962, 4.621422), 4326) where cliente_id = 1393;
-- 1394: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1251147, 4.6056285), 4326) where cliente_id = 1394;
-- 1395: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1194883, 4.6178864), 4326) where cliente_id = 1395;
-- 1396: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.15836829999999, 4.6404553), 4326) where cliente_id = 1396;
-- 1397: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11518749999999, 4.6171127), 4326) where cliente_id = 1397;
-- 1398: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11815299999999, 4.621817), 4326) where cliente_id = 1398;
-- 1399: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1083544, 4.6157714), 4326) where cliente_id = 1399;
-- 1400: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1078733, 4.6140971), 4326) where cliente_id = 1400;
-- 1401: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1086947, 4.6158191), 4326) where cliente_id = 1401;
-- 1402: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11132599999999, 4.6204105), 4326) where cliente_id = 1402;
-- 1403: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11328150000001, 4.6218743), 4326) where cliente_id = 1403;
-- 1404: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1499384, 4.632785300000001), 4326) where cliente_id = 1404;
-- 1405: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1039144, 4.6143622), 4326) where cliente_id = 1405;
-- 1406: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1092855, 4.6002678), 4326) where cliente_id = 1406;
-- 1407: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11085059999999, 4.6017227), 4326) where cliente_id = 1407;
-- 1408: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1109544, 4.6016865), 4326) where cliente_id = 1408;
-- 1409: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11188179999999, 4.6030793), 4326) where cliente_id = 1409;
-- 1410: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1164187, 4.6066729), 4326) where cliente_id = 1410;
-- 1411: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08498930000002, 4.6128323), 4326) where cliente_id = 1411;
-- 1412: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0951872, 4.602242599999999), 4326) where cliente_id = 1412;
-- 1413: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09706, 4.602202), 4326) where cliente_id = 1413;
-- 1414: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09927429999999, 4.6129144), 4326) where cliente_id = 1414;
-- 1415: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0991032, 4.6127156), 4326) where cliente_id = 1415;
-- 1416: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1109476, 4.607634399999999), 4326) where cliente_id = 1416;
-- 1417: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.113112, 4.612579999999999), 4326) where cliente_id = 1417;
-- 1418: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1122738, 4.6135888), 4326) where cliente_id = 1418;
-- 1419: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11046189999999, 4.614576899999999), 4326) where cliente_id = 1419;
-- 1420: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.118387, 4.616378), 4326) where cliente_id = 1420;
-- 1421: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1126298, 4.6215193), 4326) where cliente_id = 1421;
-- 1422: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.108544, 4.630097999999999), 4326) where cliente_id = 1422;
-- 1423: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1207615, 4.6181199), 4326) where cliente_id = 1423;
-- 1424: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1174862, 4.6222768), 4326) where cliente_id = 1424;
-- 1425: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1192961, 4.6236913), 4326) where cliente_id = 1425;
-- 1426: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.118031, 4.626228999999999), 4326) where cliente_id = 1426;
-- 1427: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.119451, 4.624620999999999), 4326) where cliente_id = 1427;
-- 1428: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1197255, 4.6348736), 4326) where cliente_id = 1428;
-- 1429: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11944319999999, 4.6355626), 4326) where cliente_id = 1429;
-- 1430: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11958249999999, 4.6361202), 4326) where cliente_id = 1430;
-- 1431: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0321665, 4.7396755), 4326) where cliente_id = 1431;
-- 1432: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.03164249999999, 4.7419647), 4326) where cliente_id = 1432;
-- 1433: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0721267, 4.6898926), 4326) where cliente_id = 1433;
-- 1434: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.074758, 4.696757), 4326) where cliente_id = 1434;
-- 1435: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0282489, 4.7291095), 4326) where cliente_id = 1435;
-- 1436: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0431739, 4.741569), 4326) where cliente_id = 1436;
-- 1437: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.02725579999999, 4.7374939), 4326) where cliente_id = 1437;
-- 1438: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0434037, 4.7414302), 4326) where cliente_id = 1438;
-- 1439: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.024181, 4.7372249), 4326) where cliente_id = 1439;
-- 1440: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0295355, 4.742610099999999), 4326) where cliente_id = 1440;
-- 1441: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.041145, 4.745838), 4326) where cliente_id = 1441;
-- 1442: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0286402, 4.7605048), 4326) where cliente_id = 1442;
-- 1443: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0323303, 4.7650678), 4326) where cliente_id = 1443;
-- 1445: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10398599999999, 4.7049791), 4326) where cliente_id = 1445;
-- 1446: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1066398, 4.7121565), 4326) where cliente_id = 1446;
-- 1447: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10427510000001, 4.7133709), 4326) where cliente_id = 1447;
-- 1448: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0980745, 4.7136163), 4326) where cliente_id = 1448;
-- 1449: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1104017, 4.7186736), 4326) where cliente_id = 1449;
-- 1450: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.035611, 4.7185856), 4326) where cliente_id = 1450;
-- 1451: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1134546, 4.7267513), 4326) where cliente_id = 1451;
-- 1452: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0388258, 4.720692), 4326) where cliente_id = 1452;
-- 1454: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0365554, 4.7646223), 4326) where cliente_id = 1454;
-- 1455: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0365717, 4.7648521), 4326) where cliente_id = 1455;
-- 1456: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0375846, 4.7633094), 4326) where cliente_id = 1456;
-- 1457: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0403025, 4.7436057), 4326) where cliente_id = 1457;
-- 1458: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0421763, 4.7414926), 4326) where cliente_id = 1458;
-- 1459: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.04336909999999, 4.741467099999999), 4326) where cliente_id = 1459;
-- 1460: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0277487, 4.7379827), 4326) where cliente_id = 1460;
-- 1461: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.029663, 4.738449), 4326) where cliente_id = 1461;
-- 1462: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.3641614, 5.084488900000001), 4326) where cliente_id = 1462;
-- 1463: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.366145, 5.533691), 4326) where cliente_id = 1463;
-- 1464: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.3659242, 5.0819167), 4326) where cliente_id = 1464;
-- 1465: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.3656676, 5.0819624), 4326) where cliente_id = 1465;
-- 1466: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.36583, 5.528902), 4326) where cliente_id = 1466;
-- 1467: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.359804, 5.523443299999999), 4326) where cliente_id = 1467;
-- 1468: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.3644053, 5.0847253), 4326) where cliente_id = 1468;
-- 1469: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.367631, 5.083556), 4326) where cliente_id = 1469;
-- 1470: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.36886820000001, 5.521310499999999), 4326) where cliente_id = 1470;
-- 1471: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.3608878, 5.5215476), 4326) where cliente_id = 1471;
-- 1472: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.342529, 5.57262), 4326) where cliente_id = 1472;
-- 1473: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.362826, 5.517228999999999), 4326) where cliente_id = 1473;
-- 1474: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.35084979999999, 5.5293433), 4326) where cliente_id = 1474;
-- 1475: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.3548859, 5.5261898), 4326) where cliente_id = 1475;
-- 1476: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.361201, 5.520963), 4326) where cliente_id = 1476;
-- 1477: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.3661619, 5.534166), 4326) where cliente_id = 1477;
-- 1478: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.37194819999999, 5.519267399999999), 4326) where cliente_id = 1478;
-- 1479: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.3477577, 5.52944), 4326) where cliente_id = 1479;
-- 1480: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.36392699999999, 5.5202477), 4326) where cliente_id = 1480;
-- 1481: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.3667332, 5.5323135), 4326) where cliente_id = 1481;
-- 1482: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.362791, 5.544921), 4326) where cliente_id = 1482;
-- 1483: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.3502026, 5.5361945), 4326) where cliente_id = 1483;
-- 1484: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.363186, 5.514627), 4326) where cliente_id = 1484;
-- 1485: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.37061, 5.520602999999999), 4326) where cliente_id = 1485;
-- 1486: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.364232, 5.523307), 4326) where cliente_id = 1486;
-- 1487: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.927849, 5.7203341), 4326) where cliente_id = 1487;
-- 1488: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.9279749, 5.7178815), 4326) where cliente_id = 1488;
-- 1489: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.9144592, 5.7424212), 4326) where cliente_id = 1489;
-- 1490: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.9278551, 5.7081822), 4326) where cliente_id = 1490;
-- 1491: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.92747229999999, 5.7186138), 4326) where cliente_id = 1491;
-- 1492: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.93535709999999, 5.7188012), 4326) where cliente_id = 1492;
-- 1493: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.9224429, 5.7113571), 4326) where cliente_id = 1493;
-- 1494: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.927691, 5.719645), 4326) where cliente_id = 1494;
-- 1495: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.927809, 5.713609), 4326) where cliente_id = 1495;
-- 1496: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.9399322, 5.7140349), 4326) where cliente_id = 1496;
-- 1497: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.9435208, 5.7144954), 4326) where cliente_id = 1497;
-- 1498: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.92981259999999, 5.7063834), 4326) where cliente_id = 1498;
-- 1499: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.9414067, 5.713125799999999), 4326) where cliente_id = 1499;
-- 1500: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.93297249999999, 5.7062409), 4326) where cliente_id = 1500;
-- 1501: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.9260752, 5.7124583), 4326) where cliente_id = 1501;
-- 1502: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.935166, 5.7068178), 4326) where cliente_id = 1502;
-- 1503: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.935346, 5.716705), 4326) where cliente_id = 1503;
-- 1504: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.936309, 5.71413), 4326) where cliente_id = 1504;
-- 1505: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.9312133, 5.7075505), 4326) where cliente_id = 1505;
-- 1506: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.94330149999999, 5.718039999999999), 4326) where cliente_id = 1506;
-- 1507: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.9384197, 5.711314199999999), 4326) where cliente_id = 1507;
-- 1508: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.91808859999999, 5.7356998), 4326) where cliente_id = 1508;
-- 1509: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.9258909, 5.718966), 4326) where cliente_id = 1509;
-- 1510: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.9312662, 5.7119901), 4326) where cliente_id = 1510;
-- 1511: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.9395153, 5.7187201), 4326) where cliente_id = 1511;
-- 1512: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.03181459999999, 5.8096247), 4326) where cliente_id = 1512;
-- 1513: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.03409880000001, 5.8378853), 4326) where cliente_id = 1513;
-- 1514: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.0474339, 5.8278484), 4326) where cliente_id = 1514;
-- 1515: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.0341397, 5.817750999999999), 4326) where cliente_id = 1515;
-- 1516: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.02926719999999, 5.8112806), 4326) where cliente_id = 1516;
-- 1518: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.02842700000001, 5.834097499999999), 4326) where cliente_id = 1518;
-- 1519: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.03061, 5.826143), 4326) where cliente_id = 1519;
-- 1520: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.029873, 5.816137800000001), 4326) where cliente_id = 1520;
-- 1521: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.1183614, 5.7777197), 4326) where cliente_id = 1521;
-- 1522: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.0263392, 5.8227178), 4326) where cliente_id = 1522;
-- 1523: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.11914039999999, 5.7830312), 4326) where cliente_id = 1523;
-- 1524: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.0339954, 5.8251944), 4326) where cliente_id = 1524;
-- 1526: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.11562649999999, 5.777450399999999), 4326) where cliente_id = 1526;
-- 1528: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.0294332, 5.8272889), 4326) where cliente_id = 1528;
-- 1529: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.11463900000001, 5.776414), 4326) where cliente_id = 1529;
-- 1530: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.0348577, 5.8238658), 4326) where cliente_id = 1530;
-- 1531: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.0303167, 5.8280692), 4326) where cliente_id = 1531;
-- 1532: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.033818, 5.825247), 4326) where cliente_id = 1532;
-- 1533: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.0181695, 5.8089656), 4326) where cliente_id = 1533;
-- 1534: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.0338075, 5.8251083), 4326) where cliente_id = 1534;
-- 1535: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.03851, 5.822937), 4326) where cliente_id = 1535;
-- 1537: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.125515, 4.5721644), 4326) where cliente_id = 1537;
-- 1538: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1255134, 4.5727531), 4326) where cliente_id = 1538;
-- 1539: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0973667, 4.6890434), 4326) where cliente_id = 1539;
-- 1540: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10220699999999, 4.6929999), 4326) where cliente_id = 1540;
-- 1541: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0983716, 4.7010834), 4326) where cliente_id = 1541;
-- 1542: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0719676, 4.6624811), 4326) where cliente_id = 1542;
-- 1543: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.092845, 4.69001), 4326) where cliente_id = 1543;
-- 1544: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10214610000001, 4.6927378), 4326) where cliente_id = 1544;
-- 1545: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1047088, 4.6946825), 4326) where cliente_id = 1545;
-- 1546: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1487981, 4.553773899999999), 4326) where cliente_id = 1546;
-- 1547: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1143988, 4.6803507), 4326) where cliente_id = 1547;
-- 1548: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.104156, 4.684836), 4326) where cliente_id = 1548;
-- 1549: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1044064, 4.6849348), 4326) where cliente_id = 1549;
-- 1550: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10463639999999, 4.685556), 4326) where cliente_id = 1550;
-- 1551: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1077164, 4.6918821), 4326) where cliente_id = 1551;
-- 1552: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09742469999999, 4.6880128), 4326) where cliente_id = 1552;
-- 1553: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.097454, 4.688954), 4326) where cliente_id = 1553;
-- 1554: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1012404, 4.692428), 4326) where cliente_id = 1554;
-- 1555: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.104756, 4.694669), 4326) where cliente_id = 1555;
-- 1556: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0975117, 4.6901776), 4326) where cliente_id = 1556;
-- 1557: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.092302, 4.6907591), 4326) where cliente_id = 1557;
-- 1558: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09669199999999, 4.695626499999999), 4326) where cliente_id = 1558;
-- 1559: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1017437, 4.6999647), 4326) where cliente_id = 1559;
-- 1560: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0909122, 4.695952999999999), 4326) where cliente_id = 1560;
-- 1561: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0883889, 4.678426), 4326) where cliente_id = 1561;
-- 1562: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.085483, 4.686097), 4326) where cliente_id = 1562;
-- 1563: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0969604, 4.675943999999999), 4326) where cliente_id = 1563;
-- 1564: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1126374, 4.6562443), 4326) where cliente_id = 1564;
-- 1565: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0529619, 4.701156), 4326) where cliente_id = 1565;
-- 1566: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1466351, 4.6704611), 4326) where cliente_id = 1566;
-- 1567: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14800559999999, 4.675127499999999), 4326) where cliente_id = 1567;
-- 1568: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.143373, 4.669789), 4326) where cliente_id = 1568;
-- 1569: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.166935, 4.695635999999999), 4326) where cliente_id = 1569;
-- 1570: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1648529, 4.6955111), 4326) where cliente_id = 1570;
-- 1571: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1406323, 4.6775985), 4326) where cliente_id = 1571;
-- 1572: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14791799999999, 4.690892), 4326) where cliente_id = 1572;
-- 1573: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.149035, 4.691781), 4326) where cliente_id = 1573;
-- 1574: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.03703229999999, 4.6908354), 4326) where cliente_id = 1574;
-- 1575: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09274830000001, 4.609942600000001), 4326) where cliente_id = 1575;
-- 1576: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1486788, 4.621416), 4326) where cliente_id = 1576;
-- 1577: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.15061, 4.60318), 4326) where cliente_id = 1577;
-- 1578: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0889885, 4.6044641), 4326) where cliente_id = 1578;
-- 1579: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0885278, 4.6043615), 4326) where cliente_id = 1579;
-- 1580: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0886285, 4.604538100000001), 4326) where cliente_id = 1580;
-- 1581: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0776798, 4.6046535), 4326) where cliente_id = 1581;
-- 1582: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07380890000002, 4.6111645), 4326) where cliente_id = 1582;
-- 1583: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0394525, 4.6952674), 4326) where cliente_id = 1583;
-- 1584: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.069383, 4.619497), 4326) where cliente_id = 1584;
-- 1585: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1179796, 4.569286), 4326) where cliente_id = 1585;
-- 1586: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10622090000001, 4.5854181), 4326) where cliente_id = 1586;
-- 1587: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1053896, 4.5775624), 4326) where cliente_id = 1587;
-- 1588: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1557475, 4.6048877), 4326) where cliente_id = 1588;
-- 1589: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1179947, 4.5676466), 4326) where cliente_id = 1589;
-- 1590: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1279083, 4.5632723), 4326) where cliente_id = 1590;
-- 1591: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1407315, 4.5817422), 4326) where cliente_id = 1591;
-- 1592: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12356009999999, 4.558040500000001), 4326) where cliente_id = 1592;
-- 1593: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1126503, 4.5699293), 4326) where cliente_id = 1593;
-- 1594: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.137255, 4.562873), 4326) where cliente_id = 1594;
-- 1595: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.119821, 4.586483), 4326) where cliente_id = 1595;
-- 1597: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13960879999999, 4.5829751), 4326) where cliente_id = 1597;
-- 1598: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1311925, 4.567379799999999), 4326) where cliente_id = 1598;
-- 1599: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0660238, 4.6567029), 4326) where cliente_id = 1599;
-- 1600: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.06649070000002, 4.6570691), 4326) where cliente_id = 1600;
-- 1601: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1159607, 4.7036148), 4326) where cliente_id = 1601;
-- 1602: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1138685, 4.709350300000001), 4326) where cliente_id = 1602;
-- 1603: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1174046, 4.7039851), 4326) where cliente_id = 1603;
-- 1604: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11729129999999, 4.709204), 4326) where cliente_id = 1604;
-- 1605: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1228035, 4.7072572), 4326) where cliente_id = 1605;
-- 1606: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1245836, 4.7113236), 4326) where cliente_id = 1606;
-- 1607: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1197756, 4.7152704), 4326) where cliente_id = 1607;
-- 1608: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.131647, 4.700895), 4326) where cliente_id = 1608;
-- 1609: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1265136, 4.7120791), 4326) where cliente_id = 1609;
-- 1610: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1014428, 4.728448999999999), 4326) where cliente_id = 1610;
-- 1611: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.107522, 4.732260999999999), 4326) where cliente_id = 1611;
-- 1612: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1070364, 4.738747), 4326) where cliente_id = 1612;
-- 1613: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1070092, 4.738786), 4326) where cliente_id = 1613;
-- 1614: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1240315, 4.7426917), 4326) where cliente_id = 1614;
-- 1615: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10615969999999, 4.739897), 4326) where cliente_id = 1615;
-- 1616: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10398700000002, 4.739768), 4326) where cliente_id = 1616;
-- 1617: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.126378, 4.744562), 4326) where cliente_id = 1617;
-- 1618: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0988349, 4.741753999999999), 4326) where cliente_id = 1618;
-- 1619: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10092019999999, 4.742798), 4326) where cliente_id = 1619;
-- 1620: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1142205, 4.7469334), 4326) where cliente_id = 1620;
-- 1621: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1149507, 4.7469851), 4326) where cliente_id = 1621;
-- 1622: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11962299999999, 4.747419), 4326) where cliente_id = 1622;
-- 1623: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1118865, 4.7493359), 4326) where cliente_id = 1623;
-- 1624: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0844426, 4.737905899999999), 4326) where cliente_id = 1624;
-- 1625: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08450119999999, 4.7401219), 4326) where cliente_id = 1625;
-- 1626: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1238414, 4.7163366), 4326) where cliente_id = 1626;
-- 1627: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1300975, 4.7197247), 4326) where cliente_id = 1627;
-- 1628: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.141048, 4.712472), 4326) where cliente_id = 1628;
-- 1629: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1410422, 4.713330600000001), 4326) where cliente_id = 1629;
-- 1630: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1411648, 4.7141642), 4326) where cliente_id = 1630;
-- 1631: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09919599999999, 4.608215), 4326) where cliente_id = 1631;
-- 1632: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10920639999999, 4.7042784), 4326) where cliente_id = 1632;
-- 1633: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08494639999999, 4.7401078), 4326) where cliente_id = 1633;
-- 1634: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0854166, 4.7408671), 4326) where cliente_id = 1634;
-- 1635: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08551179999999, 4.7410782), 4326) where cliente_id = 1635;
-- 1636: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08692409999999, 4.7446666), 4326) where cliente_id = 1636;
-- 1637: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.03161879999999, 4.7304509), 4326) where cliente_id = 1637;
-- 1638: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08117279999999, 4.754222599999999), 4326) where cliente_id = 1638;
-- 1639: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.084203, 4.756267999999999), 4326) where cliente_id = 1639;
-- 1640: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08523199999999, 4.756832999999999), 4326) where cliente_id = 1640;
-- 1641: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0809929, 4.7539338), 4326) where cliente_id = 1641;
-- 1642: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0820292, 4.7562614), 4326) where cliente_id = 1642;
-- 1643: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1011079, 4.7311369), 4326) where cliente_id = 1643;
-- 1644: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0856276, 4.7561198), 4326) where cliente_id = 1644;
-- 1645: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11050139999999, 4.735019299999999), 4326) where cliente_id = 1645;
-- 1647: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1141547, 4.7581628), 4326) where cliente_id = 1647;
-- 1649: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1165299, 4.7436717), 4326) where cliente_id = 1649;
-- 1650: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07141709999999, 4.7132172), 4326) where cliente_id = 1650;
-- 1651: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.096261, 4.7257619), 4326) where cliente_id = 1651;
-- 1652: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.054169, 4.713136), 4326) where cliente_id = 1652;
-- 1653: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.052927, 4.7157559), 4326) where cliente_id = 1653;
-- 1654: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0593339, 4.7163475), 4326) where cliente_id = 1654;
-- 1655: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.059461, 4.7161062), 4326) where cliente_id = 1655;
-- 1656: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.05939599999999, 4.7163769), 4326) where cliente_id = 1656;
-- 1657: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07199179999999, 4.7191538), 4326) where cliente_id = 1657;
-- 1658: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0561178, 4.7185519), 4326) where cliente_id = 1658;
-- 1659: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0717786, 4.724596399999999), 4326) where cliente_id = 1659;
-- 1660: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0890794, 4.7351053), 4326) where cliente_id = 1660;
-- 1661: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0888308, 4.7347804), 4326) where cliente_id = 1661;
-- 1662: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09430449999999, 4.7376441), 4326) where cliente_id = 1662;
-- 1663: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.092095, 4.7367662), 4326) where cliente_id = 1663;
-- 1664: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.093498, 4.7374592), 4326) where cliente_id = 1664;
-- 1665: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0851192, 4.7351876), 4326) where cliente_id = 1665;
-- 1666: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1242554, 4.7452833), 4326) where cliente_id = 1666;
-- 1667: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.06051939999999, 4.7264322), 4326) where cliente_id = 1667;
-- 1668: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0554508, 4.7568351), 4326) where cliente_id = 1668;
-- 1669: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0516286, 4.7655392), 4326) where cliente_id = 1669;
-- 1670: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0987322, 4.732577300000001), 4326) where cliente_id = 1670;
-- 1671: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0499296, 4.7331747), 4326) where cliente_id = 1671;
-- 1672: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.053788, 4.714387), 4326) where cliente_id = 1672;
-- 1673: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.05354559999999, 4.716273999999999), 4326) where cliente_id = 1673;
-- 1674: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.05328949999999, 4.716372), 4326) where cliente_id = 1674;
-- 1675: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0534974, 4.7163385), 4326) where cliente_id = 1675;
-- 1676: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0544384, 4.7159698), 4326) where cliente_id = 1676;
-- 1677: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0543442, 4.7160569), 4326) where cliente_id = 1677;
-- 1678: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.05376389999999, 4.7186954), 4326) where cliente_id = 1678;
-- 1679: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.05772209999999, 4.7221242), 4326) where cliente_id = 1679;
-- 1680: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0633881, 4.7451012), 4326) where cliente_id = 1680;
-- 1681: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0633816, 4.7451781), 4326) where cliente_id = 1681;
-- 1682: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08707509999999, 4.7309301), 4326) where cliente_id = 1682;
-- 1683: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09092629999999, 4.7403208), 4326) where cliente_id = 1683;
-- 1684: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07465429999999, 4.6188411), 4326) where cliente_id = 1684;
-- 1685: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1779485, 4.5921966), 4326) where cliente_id = 1685;
-- 1686: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.18257059999999, 4.6090386), 4326) where cliente_id = 1686;
-- 1687: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0888488, 4.5290126), 4326) where cliente_id = 1687;
-- 1688: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.04787739999999, 4.6841259), 4326) where cliente_id = 1688;
-- 1689: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0365073, 4.694427999999999), 4326) where cliente_id = 1689;
-- 1690: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0302111, 4.697450799999999), 4326) where cliente_id = 1690;
-- 1691: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0748164, 4.6240501), 4326) where cliente_id = 1691;
-- 1692: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0754374, 4.6241393), 4326) where cliente_id = 1692;
-- 1693: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0736186, 4.625264899999999), 4326) where cliente_id = 1693;
-- 1694: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0724319, 4.63835), 4326) where cliente_id = 1694;
-- 1695: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.068967, 4.6386151), 4326) where cliente_id = 1695;
-- 1696: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.131929, 4.7004589), 4326) where cliente_id = 1696;
-- 1697: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.143119, 4.709948), 4326) where cliente_id = 1697;
-- 1698: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1124031, 4.6948086), 4326) where cliente_id = 1698;
-- 1699: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11317869999999, 4.695240699999999), 4326) where cliente_id = 1699;
-- 1700: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1256901, 4.7053956), 4326) where cliente_id = 1700;
-- 1701: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10784699999999, 4.6939739), 4326) where cliente_id = 1701;
-- 1702: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12525509999999, 4.7153062), 4326) where cliente_id = 1702;
-- 1703: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10897000000001, 4.702782), 4326) where cliente_id = 1703;
-- 1704: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1778511, 4.6295899), 4326) where cliente_id = 1704;
-- 1706: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1784251, 4.6259795), 4326) where cliente_id = 1706;
-- 1707: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.18054479999999, 4.628940800000001), 4326) where cliente_id = 1707;
-- 1708: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1800251, 4.628134), 4326) where cliente_id = 1708;
-- 1716: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1876405, 4.6296441), 4326) where cliente_id = 1716;
-- 1717: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2035685, 4.6226786), 4326) where cliente_id = 1717;
-- 1719: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1842813, 4.6208531), 4326) where cliente_id = 1719;
-- 1722: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.186318, 4.624838599999999), 4326) where cliente_id = 1722;
-- 1724: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1941233, 4.6216807), 4326) where cliente_id = 1724;
-- 1725: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1688374, 4.6194353), 4326) where cliente_id = 1725;
-- 1726: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.182779, 4.6129829), 4326) where cliente_id = 1726;
-- 1727: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1723888, 4.6258013), 4326) where cliente_id = 1727;
-- 1728: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1660948, 4.6100074), 4326) where cliente_id = 1728;
-- 1729: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.17265920000001, 4.6224189), 4326) where cliente_id = 1729;
-- 1730: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.16897519999999, 4.612335499999999), 4326) where cliente_id = 1730;
-- 1731: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1690782, 4.6125794), 4326) where cliente_id = 1731;
-- 1732: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.171977, 4.6169901), 4326) where cliente_id = 1732;
-- 1733: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1687106, 4.6069038), 4326) where cliente_id = 1733;
-- 1734: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1777718, 4.6219008), 4326) where cliente_id = 1734;
-- 1735: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1750134, 4.6169912), 4326) where cliente_id = 1735;
-- 1736: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1645332, 4.6027629), 4326) where cliente_id = 1736;
-- 1737: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.17214179999999, 4.6095027), 4326) where cliente_id = 1737;
-- 1738: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.15722269999999, 4.5996584), 4326) where cliente_id = 1738;
-- 1739: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1578251, 4.5999474), 4326) where cliente_id = 1739;
-- 1740: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1694461, 4.5683082), 4326) where cliente_id = 1740;
-- 1741: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1607928, 4.5999055), 4326) where cliente_id = 1741;
-- 1742: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1770209, 4.6127455), 4326) where cliente_id = 1742;
-- 1743: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1777342, 4.6137643), 4326) where cliente_id = 1743;
-- 1744: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1871378, 4.6155023), 4326) where cliente_id = 1744;
-- 1746: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1885767, 4.6171698), 4326) where cliente_id = 1746;
-- 1747: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1987831, 4.6130048), 4326) where cliente_id = 1747;
-- 1748: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1979257, 4.6163273), 4326) where cliente_id = 1748;
-- 1749: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2005361, 4.6052158), 4326) where cliente_id = 1749;
-- 1751: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.20686719999999, 4.6090181), 4326) where cliente_id = 1751;
-- 1753: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.21002410000001, 4.612919799999999), 4326) where cliente_id = 1753;
-- 1754: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.214433, 4.614212), 4326) where cliente_id = 1754;
-- 1755: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1989516, 4.624346099999999), 4326) where cliente_id = 1755;
-- 1756: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.199505, 4.626221999999999), 4326) where cliente_id = 1756;
-- 1757: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1994062, 4.6265318), 4326) where cliente_id = 1757;
-- 1758: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.199682, 4.627255), 4326) where cliente_id = 1758;
-- 1759: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2000845, 4.6286778), 4326) where cliente_id = 1759;
-- 1760: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2026948, 4.6218803), 4326) where cliente_id = 1760;
-- 1762: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1852693, 4.6235124), 4326) where cliente_id = 1762;
-- 1763: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1838406, 4.625753899999999), 4326) where cliente_id = 1763;
-- 1764: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1862341, 4.6280275), 4326) where cliente_id = 1764;
-- 1766: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1878394, 4.6263814), 4326) where cliente_id = 1766;
-- 1767: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.21321879999999, 4.6144557), 4326) where cliente_id = 1767;
-- 1768: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.20064119999999, 4.6185947), 4326) where cliente_id = 1768;
-- 1769: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.185112, 4.624614), 4326) where cliente_id = 1769;
-- 1770: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1929454, 4.6217747), 4326) where cliente_id = 1770;
-- 1771: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1945868, 4.6212837), 4326) where cliente_id = 1771;
-- 1772: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1971184, 4.6203933), 4326) where cliente_id = 1772;
-- 1773: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1998042, 4.6195903), 4326) where cliente_id = 1773;
-- 1774: GEOMETRIC_CENTER — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0401062, 4.8760659), 4326) where cliente_id = 1774;
-- 1775: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1812209, 4.6274869), 4326) where cliente_id = 1775;
-- 1777: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.173374, 4.625538), 4326) where cliente_id = 1777;
-- 1778: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2040542, 4.6224253), 4326) where cliente_id = 1778;
-- 1779: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.20547959999999, 4.6216284), 4326) where cliente_id = 1779;
-- 1783: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.201781, 4.627755), 4326) where cliente_id = 1783;
-- 1792: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1929292, 4.605217), 4326) where cliente_id = 1792;
-- 1793: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1765674, 4.613067399999999), 4326) where cliente_id = 1793;
-- 1794: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.177549, 4.6120816), 4326) where cliente_id = 1794;
-- 1795: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1772292, 4.6124497), 4326) where cliente_id = 1795;
-- 1796: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.17796489999999, 4.6112035), 4326) where cliente_id = 1796;
-- 1797: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1698121, 4.6198127), 4326) where cliente_id = 1797;
-- 1798: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1680986, 4.6228451), 4326) where cliente_id = 1798;
-- 1799: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1959985, 4.607793), 4326) where cliente_id = 1799;
-- 1801: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.20004999999999, 4.608693), 4326) where cliente_id = 1801;
-- 1802: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.20004999999999, 4.608693), 4326) where cliente_id = 1802;
-- 1803: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0935949, 4.582878), 4326) where cliente_id = 1803;
-- 1804: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1988053, 4.6107607), 4326) where cliente_id = 1804;
-- 1805: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3638971, 4.340737499999999), 4326) where cliente_id = 1805;
-- 1806: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0559755, 4.8665924), 4326) where cliente_id = 1806;
-- 1807: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1866028, 4.612411799999999), 4326) where cliente_id = 1807;
-- 1808: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.18684999999999, 4.612324), 4326) where cliente_id = 1808;
-- 1809: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1831876, 4.6037155), 4326) where cliente_id = 1809;
-- 1810: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.18121769999999, 4.5999443), 4326) where cliente_id = 1810;
-- 1811: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1924923, 4.6099458), 4326) where cliente_id = 1811;
-- 1812: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.191749, 4.6022299), 4326) where cliente_id = 1812;
-- 1813: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.19516630000001, 4.6136859), 4326) where cliente_id = 1813;
-- 1814: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1953426, 4.614756), 4326) where cliente_id = 1814;
-- 1815: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1959997, 4.6037587), 4326) where cliente_id = 1815;
-- 1816: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.199792, 4.604064999999999), 4326) where cliente_id = 1816;
-- 1817: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1987305, 4.612316499999999), 4326) where cliente_id = 1817;
-- 1818: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1528058, 4.596631299999999), 4326) where cliente_id = 1818;
-- 1819: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11711729999999, 4.5720943), 4326) where cliente_id = 1819;
-- 1820: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1832285, 4.6293689), 4326) where cliente_id = 1820;
-- 1822: ROOFTOP — se movio 0.1 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1971922, 4.6152139), 4326) where cliente_id = 1822;
-- 1823: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2019622, 4.6087888), 4326) where cliente_id = 1823;
-- 1824: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2068736, 4.607287599999999), 4326) where cliente_id = 1824;
-- 1825: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1872009, 4.6012618), 4326) where cliente_id = 1825;
-- 1826: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.146136, 4.62742), 4326) where cliente_id = 1826;
-- 1827: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1876432, 4.601383), 4326) where cliente_id = 1827;
-- 1829: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.152198, 4.629755299999999), 4326) where cliente_id = 1829;
-- 1830: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.17350270000001, 4.611915199999999), 4326) where cliente_id = 1830;
-- 1831: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1766738, 4.6183241), 4326) where cliente_id = 1831;
-- 1832: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1964144, 4.6121215), 4326) where cliente_id = 1832;
-- 1833: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1809289, 4.6178108), 4326) where cliente_id = 1833;
-- 1834: GEOMETRIC_CENTER — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.177695, 4.620621), 4326) where cliente_id = 1834;
-- 1835: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.19829299999999, 4.6152925), 4326) where cliente_id = 1835;
-- 1836: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1821356, 4.6187223), 4326) where cliente_id = 1836;
-- 1837: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.18563619999999, 4.621015), 4326) where cliente_id = 1837;
-- 1838: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1698863, 4.6141463), 4326) where cliente_id = 1838;
-- 1839: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0257585, 4.918874199999999), 4326) where cliente_id = 1839;
-- 1840: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1066721, 4.7081865), 4326) where cliente_id = 1840;
-- 1841: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.21913359999999, 4.7123005), 4326) where cliente_id = 1841;
-- 1842: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2629869, 4.7334634), 4326) where cliente_id = 1842;
-- 1843: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2629577, 4.7334429), 4326) where cliente_id = 1843;
-- 1846: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2777953, 4.7321538), 4326) where cliente_id = 1846;
-- 1848: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.05962579999999, 4.8638407), 4326) where cliente_id = 1848;
-- 1849: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0481794, 4.6760096), 4326) where cliente_id = 1849;
-- 1850: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0647335, 4.65159), 4326) where cliente_id = 1850;
-- 1851: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0666717, 4.657182), 4326) where cliente_id = 1851;
-- 1852: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0699936, 4.6594599), 4326) where cliente_id = 1852;
-- 1853: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07872789999999, 4.672015600000001), 4326) where cliente_id = 1853;
-- 1854: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0652352, 4.683616799999999), 4326) where cliente_id = 1854;
-- 1855: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07193509999999, 4.660967299999999), 4326) where cliente_id = 1855;
-- 1856: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0636025, 4.6546994), 4326) where cliente_id = 1856;
-- 1857: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0656867, 4.6562139), 4326) where cliente_id = 1857;
-- 1858: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0724705, 4.6516573), 4326) where cliente_id = 1858;
-- 1859: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0655713, 4.6812712), 4326) where cliente_id = 1859;
-- 1860: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.104981, 4.668545), 4326) where cliente_id = 1860;
-- 1861: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0950565, 4.7061797), 4326) where cliente_id = 1861;
-- 1862: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.034392, 4.764565), 4326) where cliente_id = 1862;
-- 1863: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1031337, 4.7177544), 4326) where cliente_id = 1863;
-- 1864: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.089794, 4.700638), 4326) where cliente_id = 1864;
-- 1865: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.092308, 4.704334999999999), 4326) where cliente_id = 1865;
-- 1866: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1014467, 4.7129144), 4326) where cliente_id = 1866;
-- 1867: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.138621, 4.559241), 4326) where cliente_id = 1867;
-- 1868: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14893930000001, 4.5486042), 4326) where cliente_id = 1868;
-- 1869: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.106661, 4.586608), 4326) where cliente_id = 1869;
-- 1870: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09733179999999, 4.592681), 4326) where cliente_id = 1870;
-- 1871: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2440538, 4.5753188), 4326) where cliente_id = 1871;
-- 1872: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2413748, 4.573969), 4326) where cliente_id = 1872;
-- 1873: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.15921159999999, 4.655879), 4326) where cliente_id = 1873;
-- 1875: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0758475, 4.5811509), 4326) where cliente_id = 1875;
-- 1877: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10937009999999, 4.548642699999999), 4326) where cliente_id = 1877;
-- 1878: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0899786, 4.540533), 4326) where cliente_id = 1878;
-- 1881: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.19241099999999, 4.623101999999999), 4326) where cliente_id = 1881;
-- 1882: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1521798, 4.5707403), 4326) where cliente_id = 1882;
-- 1883: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.141852, 4.562316), 4326) where cliente_id = 1883;
-- 1884: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.19197009999999, 4.5964208), 4326) where cliente_id = 1884;
-- 1885: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1968831, 4.596538499999999), 4326) where cliente_id = 1885;
-- 1886: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1951879, 4.5917572), 4326) where cliente_id = 1886;
-- 1889: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1235779, 4.6344093), 4326) where cliente_id = 1889;
-- 1892: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1169085, 4.5541801), 4326) where cliente_id = 1892;
-- 1893: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2051922, 4.6173211), 4326) where cliente_id = 1893;
-- 1894: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.163989, 4.6233434), 4326) where cliente_id = 1894;
-- 1895: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.3657202, 5.535454199999999), 4326) where cliente_id = 1895;
-- 1896: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.3663596, 5.533398600000001), 4326) where cliente_id = 1896;
-- 1897: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.36531459999999, 5.53306), 4326) where cliente_id = 1897;
-- 1899: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.36647549999999, 5.5332064), 4326) where cliente_id = 1899;
-- 1901: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.3698775, 5.5185146), 4326) where cliente_id = 1901;
-- 1902: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.3603448, 5.5182875), 4326) where cliente_id = 1902;
-- 1903: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.3620952, 5.542019499999999), 4326) where cliente_id = 1903;
-- 1904: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.3510434, 5.527919), 4326) where cliente_id = 1904;
-- 1905: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.3481018, 5.535809899999999), 4326) where cliente_id = 1905;
-- 1906: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.3412469, 5.5713474), 4326) where cliente_id = 1906;
-- 1907: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.35945199999999, 5.516505), 4326) where cliente_id = 1907;
-- 1908: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.366372, 5.535343999999999), 4326) where cliente_id = 1908;
-- 1910: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.365873, 5.5348445), 4326) where cliente_id = 1910;
-- 1911: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.3659242, 5.525280599999999), 4326) where cliente_id = 1911;
-- 1912: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.33408349999999, 5.570854799999999), 4326) where cliente_id = 1912;
-- 1913: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.36628750000001, 5.5333168), 4326) where cliente_id = 1913;
-- 1914: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.36365599999999, 5.5436947), 4326) where cliente_id = 1914;
-- 1915: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.35084979999999, 5.5293433), 4326) where cliente_id = 1915;
-- 1916: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.3692949, 5.509386000000001), 4326) where cliente_id = 1916;
-- 1918: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.3684273, 5.5185913), 4326) where cliente_id = 1918;
-- 1920: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.35243, 5.545466999999999), 4326) where cliente_id = 1920;
-- 1921: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.3649231, 5.542239299999999), 4326) where cliente_id = 1921;
-- 1922: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.362331, 5.5185675), 4326) where cliente_id = 1922;
-- 1923: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.3620636, 5.0821647), 4326) where cliente_id = 1923;
-- 1924: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.35978709999999, 5.5147362), 4326) where cliente_id = 1924;
-- 1925: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.364232, 5.515577), 4326) where cliente_id = 1925;
-- 1926: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.3396656, 5.5686854), 4326) where cliente_id = 1926;
-- 1927: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.9370778, 5.7196396), 4326) where cliente_id = 1927;
-- 1928: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.93879799999999, 5.715750799999999), 4326) where cliente_id = 1928;
-- 1929: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.0416269, 5.8349613), 4326) where cliente_id = 1929;
-- 1931: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.0354247, 5.824999399999999), 4326) where cliente_id = 1931;
-- 1932: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.032389, 5.811392), 4326) where cliente_id = 1932;
-- 1933: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.0478907, 5.8271242), 4326) where cliente_id = 1933;
-- 1934: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.03591089999999, 5.822585), 4326) where cliente_id = 1934;
-- 1935: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.028449, 5.826032000000001), 4326) where cliente_id = 1935;
-- 1936: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.03371899999999, 5.824384999999999), 4326) where cliente_id = 1936;
-- 1937: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.02694149999999, 5.8232963), 4326) where cliente_id = 1937;
-- 1938: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.0351039, 5.823556900000001), 4326) where cliente_id = 1938;
-- 1939: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.0317165, 5.8251465), 4326) where cliente_id = 1939;
-- 1940: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.11572, 5.782274), 4326) where cliente_id = 1940;
-- 1942: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.03028599999999, 5.830484), 4326) where cliente_id = 1942;
-- 1943: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.0317731, 5.824864799999999), 4326) where cliente_id = 1943;
-- 1944: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.0324467, 5.8259709), 4326) where cliente_id = 1944;
-- 1945: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.0332291, 5.8247008), 4326) where cliente_id = 1945;
-- 1946: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.034395, 5.818098000000001), 4326) where cliente_id = 1946;
-- 1947: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.042763, 5.824773599999999), 4326) where cliente_id = 1947;
-- 1948: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.03212119999999, 5.8254282), 4326) where cliente_id = 1948;
-- 1949: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.822846, 5.606588899999999), 4326) where cliente_id = 1949;
-- 1951: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.8289776, 5.6048312), 4326) where cliente_id = 1951;
-- 1953: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.8233236, 5.6075709), 4326) where cliente_id = 1953;
-- 1954: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.816639, 5.616575), 4326) where cliente_id = 1954;
-- 1955: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.817969, 5.612448), 4326) where cliente_id = 1955;
-- 1956: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.81469799999999, 5.6187693), 4326) where cliente_id = 1956;
-- 1957: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.8192485, 5.6154788), 4326) where cliente_id = 1957;
-- 1958: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.8169273, 5.615967599999999), 4326) where cliente_id = 1958;
-- 1960: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09788999999999, 4.6899423), 4326) where cliente_id = 1960;
-- 1961: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1078394, 4.6806488), 4326) where cliente_id = 1961;
-- 1962: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0882909, 4.683199699999999), 4326) where cliente_id = 1962;
-- 1963: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10034089999999, 4.6938116), 4326) where cliente_id = 1963;
-- 1964: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1111742, 4.6829965), 4326) where cliente_id = 1964;
-- 1965: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0979744, 4.6887148), 4326) where cliente_id = 1965;
-- 1966: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.106844, 4.682257), 4326) where cliente_id = 1966;
-- 1967: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10444670000001, 4.6889657), 4326) where cliente_id = 1967;
-- 1968: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0979456, 4.6991494), 4326) where cliente_id = 1968;
-- 1969: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1090093, 4.6731175), 4326) where cliente_id = 1969;
-- 1970: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.086129, 4.692056), 4326) where cliente_id = 1970;
-- 1971: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09813799999999, 4.699002999999999), 4326) where cliente_id = 1971;
-- 1972: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1030304, 4.6986907), 4326) where cliente_id = 1972;
-- 1973: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09466909999999, 4.6791233), 4326) where cliente_id = 1973;
-- 1974: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1451155, 4.685580799999999), 4326) where cliente_id = 1974;
-- 1975: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0940596, 4.630118299999999), 4326) where cliente_id = 1975;
-- 1976: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.121161, 4.673031), 4326) where cliente_id = 1976;
-- 1977: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12966779999999, 4.6565292), 4326) where cliente_id = 1977;
-- 1978: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0717942, 4.6057233), 4326) where cliente_id = 1978;
-- 1979: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0703803, 4.6044054), 4326) where cliente_id = 1979;
-- 1980: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0700313, 4.6053391), 4326) where cliente_id = 1980;
-- 1981: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07066449999999, 4.6059415), 4326) where cliente_id = 1981;
-- 1982: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.22361699999999, 4.572254), 4326) where cliente_id = 1982;
-- 1983: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0864267, 4.595554799999999), 4326) where cliente_id = 1983;
-- 1984: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.02208689999999, 4.742935999999999), 4326) where cliente_id = 1984;
-- 1985: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10113059999999, 4.604453299999999), 4326) where cliente_id = 1985;
-- 1986: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10113059999999, 4.604453299999999), 4326) where cliente_id = 1986;
-- 1987: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07905099999999, 4.609608), 4326) where cliente_id = 1987;
-- 1988: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.04666999999999, 4.676767), 4326) where cliente_id = 1988;
-- 1989: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0773049, 4.605185), 4326) where cliente_id = 1989;
-- 1990: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0668429, 4.6291358), 4326) where cliente_id = 1990;
-- 1991: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.044009, 4.6943149), 4326) where cliente_id = 1991;
-- 1992: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0668803, 4.643362799999999), 4326) where cliente_id = 1992;
-- 1993: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07134479999999, 4.6227235), 4326) where cliente_id = 1993;
-- 1994: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.06798289999999, 4.6420144), 4326) where cliente_id = 1994;
-- 1995: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07610799999999, 4.632844599999999), 4326) where cliente_id = 1995;
-- 1996: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0768609, 4.5894933), 4326) where cliente_id = 1996;
-- 1997: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0573213, 4.6492935), 4326) where cliente_id = 1997;
-- 1998: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0802046, 4.5896915), 4326) where cliente_id = 1998;
-- 1999: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0817259, 4.586913399999999), 4326) where cliente_id = 1999;
-- 2000: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1810089, 4.6922122), 4326) where cliente_id = 2000;
-- 2001: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0898886, 4.603704899999999), 4326) where cliente_id = 2001;
-- 2003: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0726845, 4.6269456), 4326) where cliente_id = 2003;
-- 2004: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.075497, 4.5948099), 4326) where cliente_id = 2004;
-- 2005: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0732223, 4.6058536), 4326) where cliente_id = 2005;
-- 2006: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.115096, 4.741607999999999), 4326) where cliente_id = 2006;
-- 2007: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10352929999999, 4.7418917), 4326) where cliente_id = 2007;
-- 2008: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.102356, 4.750859), 4326) where cliente_id = 2008;
-- 2009: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10081459999999, 4.756708), 4326) where cliente_id = 2009;
-- 2010: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10846599999999, 4.748455), 4326) where cliente_id = 2010;
-- 2011: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10962359999999, 4.7485414), 4326) where cliente_id = 2011;
-- 2012: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1167681, 4.7428187), 4326) where cliente_id = 2012;
-- 2013: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.085433, 4.738906), 4326) where cliente_id = 2013;
-- 2014: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0797466, 4.755927), 4326) where cliente_id = 2014;
-- 2015: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0796475, 4.7561616), 4326) where cliente_id = 2015;
-- 2016: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0846485, 4.7548602), 4326) where cliente_id = 2016;
-- 2017: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.086167, 4.755155999999999), 4326) where cliente_id = 2017;
-- 2018: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3764939, 4.3446711), 4326) where cliente_id = 2018;
-- 2020: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2228639, 4.712486999999999), 4326) where cliente_id = 2020;
-- 2021: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2282613, 4.7160413), 4326) where cliente_id = 2021;
-- 2022: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2117608, 4.7176615), 4326) where cliente_id = 2022;
-- 2023: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.36035509999999, 4.3409679), 4326) where cliente_id = 2023;
-- 2024: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0611443, 4.8601434), 4326) where cliente_id = 2024;
-- 2025: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.35224649999999, 4.813918699999999), 4326) where cliente_id = 2025;
-- 2026: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.22820899999999, 4.706268), 4326) where cliente_id = 2026;
-- 2028: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2160103, 4.7224143), 4326) where cliente_id = 2028;
-- 2030: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0322302, 4.736410999999999), 4326) where cliente_id = 2030;
-- 2031: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.230232, 4.712279), 4326) where cliente_id = 2031;
-- 2032: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2534318, 4.735680599999999), 4326) where cliente_id = 2032;
-- 2033: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.22267649999999, 4.715892200000001), 4326) where cliente_id = 2033;
-- 2034: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.81247069999999, 5.3064437), 4326) where cliente_id = 2034;
-- 2035: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.358571, 4.817631), 4326) where cliente_id = 2035;
-- 2036: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2168815, 4.7085712), 4326) where cliente_id = 2036;
-- 2038: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.051594, 4.8741229), 4326) where cliente_id = 2038;
-- 2039: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.105626, 4.80684), 4326) where cliente_id = 2039;
-- 2041: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.045954, 4.8529395), 4326) where cliente_id = 2041;
-- 2042: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.9860116, 5.0248412), 4326) where cliente_id = 2042;
-- 2043: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0563616, 4.851685799999999), 4326) where cliente_id = 2043;
-- 2044: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.35359369999999, 4.8122794), 4326) where cliente_id = 2044;
-- 2045: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.466313, 4.763018), 4326) where cliente_id = 2045;
-- 2046: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2208703, 4.7124701), 4326) where cliente_id = 2046;
-- 2047: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3519638, 4.8119896), 4326) where cliente_id = 2047;
-- 2048: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2185106, 4.706854499999999), 4326) where cliente_id = 2048;
-- 2049: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.36285529999999, 4.323272), 4326) where cliente_id = 2049;
-- 2050: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3906302, 4.3287809), 4326) where cliente_id = 2050;
-- 2051: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.03168529999999, 4.696017400000001), 4326) where cliente_id = 2051;
-- 2052: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2035559, 4.7166141), 4326) where cliente_id = 2052;
-- 2053: GEOMETRIC_CENTER — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3412766, 4.7948608), 4326) where cliente_id = 2053;
-- 2054: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.46399090000001, 4.759688), 4326) where cliente_id = 2054;
-- 2055: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2701426, 4.7353911), 4326) where cliente_id = 2055;
-- 2056: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3668153, 4.3424053), 4326) where cliente_id = 2056;
-- 2057: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2026491, 4.7114943), 4326) where cliente_id = 2057;
-- 2059: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.41590599999999, 4.271139), 4326) where cliente_id = 2059;
-- 2062: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.67963639999999, 5.3273091), 4326) where cliente_id = 2062;
-- 2063: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2667073, 4.726934600000001), 4326) where cliente_id = 2063;
-- 2064: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0036057, 5.0264663), 4326) where cliente_id = 2064;
-- 2065: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3546592, 4.8281177), 4326) where cliente_id = 2065;
-- 2066: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.26208419999999, 4.853224400000001), 4326) where cliente_id = 2066;
-- 2067: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.353016, 4.8152799), 4326) where cliente_id = 2067;
-- 2068: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.21856, 4.5750849), 4326) where cliente_id = 2068;
-- 2069: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3558382, 4.8168802), 4326) where cliente_id = 2069;
-- 2070: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0584937, 4.8635378), 4326) where cliente_id = 2070;
-- 2071: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.022487, 4.939922), 4326) where cliente_id = 2071;
-- 2072: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.363901, 4.3401825), 4326) where cliente_id = 2072;
-- 2073: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.986284, 5.0244989), 4326) where cliente_id = 2073;
-- 2074: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2524801, 4.7359453), 4326) where cliente_id = 2074;
-- 2075: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3982149, 4.331170999999999), 4326) where cliente_id = 2075;
-- 2076: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3636964, 4.3395807), 4326) where cliente_id = 2076;
-- 2077: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.22581629999999, 4.712974099999999), 4326) where cliente_id = 2077;
-- 2078: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0252586, 4.9215895), 4326) where cliente_id = 2078;
-- 2079: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.22548259999999, 4.719060799999999), 4326) where cliente_id = 2079;
-- 2080: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.22456129999999, 4.7161493), 4326) where cliente_id = 2080;
-- 2081: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.350405, 4.807284), 4326) where cliente_id = 2081;
-- 2082: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.37651699999999, 4.3463927), 4326) where cliente_id = 2082;
-- 2083: GEOMETRIC_CENTER — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0682926, 4.8673603), 4326) where cliente_id = 2083;
-- 2084: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.223102, 4.715731), 4326) where cliente_id = 2084;
-- 2085: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3695784, 4.3482726), 4326) where cliente_id = 2085;
-- 2086: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3567462, 4.811401), 4326) where cliente_id = 2086;
-- 2087: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2138974, 4.7189705), 4326) where cliente_id = 2087;
-- 2088: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.05716389999999, 4.8691973), 4326) where cliente_id = 2088;
-- 2089: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2595609, 4.7298548), 4326) where cliente_id = 2089;
-- 2090: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1034446, 4.8089944), 4326) where cliente_id = 2090;
-- 2091: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.261741, 4.8525221), 4326) where cliente_id = 2091;
-- 2092: GEOMETRIC_CENTER — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0737394, 4.9767214), 4326) where cliente_id = 2092;
-- 2093: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.099194, 4.807849), 4326) where cliente_id = 2093;
-- 2094: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.364116, 4.339836), 4326) where cliente_id = 2094;
-- 2095: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.8143271, 5.3044728), 4326) where cliente_id = 2095;
-- 2096: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2637921, 4.7285926), 4326) where cliente_id = 2096;
-- 2097: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.215277, 4.715847), 4326) where cliente_id = 2097;
-- 2098: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2781565, 4.734054899999999), 4326) where cliente_id = 2098;
-- 2099: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2022564, 4.7115847), 4326) where cliente_id = 2099;
-- 2100: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0607612, 4.865211), 4326) where cliente_id = 2100;
-- 2101: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3515839, 4.8132787), 4326) where cliente_id = 2101;
-- 2102: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.8127854, 5.3064897), 4326) where cliente_id = 2102;
-- 2103: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.9990275, 5.018375799999999), 4326) where cliente_id = 2103;
-- 2104: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0207064, 4.9185465), 4326) where cliente_id = 2104;
-- 2105: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.225454, 4.719291999999999), 4326) where cliente_id = 2105;
-- 2106: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.02152, 4.9191768), 4326) where cliente_id = 2106;
-- 2107: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.9838987, 5.028302099999999), 4326) where cliente_id = 2107;
-- 2108: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.35855339999999, 4.3403214), 4326) where cliente_id = 2108;
-- 2110: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.023926, 4.9172079), 4326) where cliente_id = 2110;
-- 2111: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.36450789999999, 4.342002799999999), 4326) where cliente_id = 2111;
-- 2112: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0246291, 4.9174789), 4326) where cliente_id = 2112;
-- 2113: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3451389, 4.8087317), 4326) where cliente_id = 2113;
-- 2114: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0417576, 4.876615999999999), 4326) where cliente_id = 2114;
-- 2115: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.993177, 5.013113), 4326) where cliente_id = 2115;
-- 2116: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0422159, 4.875629099999999), 4326) where cliente_id = 2116;
-- 2117: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0604929, 4.865136), 4326) where cliente_id = 2117;
-- 2118: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.20769299999999, 4.714484), 4326) where cliente_id = 2118;
-- 2123: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.032585, 4.920561000000001), 4326) where cliente_id = 2123;
-- 2124: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1109821, 4.6513086), 4326) where cliente_id = 2124;
-- 2125: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.061858, 4.855217), 4326) where cliente_id = 2125;
-- 2126: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.25247019999999, 4.7359222), 4326) where cliente_id = 2126;
-- 2127: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2636886, 4.7332429), 4326) where cliente_id = 2127;
-- 2128: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.268694, 4.851800799999999), 4326) where cliente_id = 2128;
-- 2129: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.145529, 4.873266999999999), 4326) where cliente_id = 2129;
-- 2130: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.4661481, 4.7611101), 4326) where cliente_id = 2130;
-- 2131: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.21913359999999, 4.7123005), 4326) where cliente_id = 2131;
-- 2133: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.05776999999999, 4.85181), 4326) where cliente_id = 2133;
-- 2135: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0639899, 4.8626501), 4326) where cliente_id = 2135;
-- 2136: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2791869, 4.733347999999999), 4326) where cliente_id = 2136;
-- 2137: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.04101039999999, 4.8761171), 4326) where cliente_id = 2137;
-- 2138: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.35855339999999, 4.3403214), 4326) where cliente_id = 2138;
-- 2139: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1943956, 4.6009324), 4326) where cliente_id = 2139;
-- 2141: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1872965, 4.6054314), 4326) where cliente_id = 2141;
-- 2143: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1419188, 4.6385216), 4326) where cliente_id = 2143;
-- 2144: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0666765, 4.6568116), 4326) where cliente_id = 2144;
-- 2145: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.141575, 4.596373), 4326) where cliente_id = 2145;
-- 2146: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1533661, 4.5788031), 4326) where cliente_id = 2146;
-- 2147: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1005557, 4.580210699999999), 4326) where cliente_id = 2147;
-- 2148: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0952774, 4.5976577), 4326) where cliente_id = 2148;
-- 2149: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.21384069999999, 4.5747763), 4326) where cliente_id = 2149;
-- 2151: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1198632, 4.6936969), 4326) where cliente_id = 2151;
-- 2152: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0848345, 4.610030399999999), 4326) where cliente_id = 2152;
-- 2153: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08338619999999, 4.6090738), 4326) where cliente_id = 2153;
-- 2154: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.088059, 4.603486999999999), 4326) where cliente_id = 2154;
-- 2155: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0559485, 4.6712413), 4326) where cliente_id = 2155;
-- 2156: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.15081359999999, 4.6816745), 4326) where cliente_id = 2156;
-- 2157: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14718289999999, 4.6744128), 4326) where cliente_id = 2157;
-- 2158: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12961330000002, 4.582697), 4326) where cliente_id = 2158;
-- 2159: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1368474, 4.5819344), 4326) where cliente_id = 2159;
-- 2160: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1376774, 4.5871689), 4326) where cliente_id = 2160;
-- 2161: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1020022, 4.6051986), 4326) where cliente_id = 2161;
-- 2162: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.088174, 4.6097279), 4326) where cliente_id = 2162;
-- 2163: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0871899, 4.6095099), 4326) where cliente_id = 2163;
-- 2164: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.089699, 4.609108), 4326) where cliente_id = 2164;
-- 2165: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0900884, 4.6114255), 4326) where cliente_id = 2165;
-- 2166: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09316799999999, 4.607748), 4326) where cliente_id = 2166;
-- 2167: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0797048, 4.6044938), 4326) where cliente_id = 2167;
-- 2168: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1166913, 4.6571752), 4326) where cliente_id = 2168;
-- 2169: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14996719999999, 4.6719889), 4326) where cliente_id = 2169;
-- 2170: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.150584, 4.669480099999999), 4326) where cliente_id = 2170;
-- 2171: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1442137, 4.674907999999999), 4326) where cliente_id = 2171;
-- 2172: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.144857, 4.675578), 4326) where cliente_id = 2172;
-- 2173: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1247637, 4.581872499999999), 4326) where cliente_id = 2173;
-- 2174: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1428347, 4.5903932), 4326) where cliente_id = 2174;
-- 2175: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1000301, 4.573501600000001), 4326) where cliente_id = 2175;
-- 2176: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1174085, 4.5691895), 4326) where cliente_id = 2176;
-- 2177: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.123892, 4.569537), 4326) where cliente_id = 2177;
-- 2178: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12401919999999, 4.5701912), 4326) where cliente_id = 2178;
-- 2179: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1193289, 4.587047), 4326) where cliente_id = 2179;
-- 2180: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11535909999999, 4.5825946), 4326) where cliente_id = 2180;
-- 2181: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10888, 4.580325000000001), 4326) where cliente_id = 2181;
-- 2182: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11535909999999, 4.5825946), 4326) where cliente_id = 2182;
-- 2183: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1346527, 4.585388099999999), 4326) where cliente_id = 2183;
-- 2184: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13048450000001, 4.5678158), 4326) where cliente_id = 2184;
-- 2185: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12862969999999, 4.5638159), 4326) where cliente_id = 2185;
-- 2187: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1047012, 4.6952642), 4326) where cliente_id = 2187;
-- 2188: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.15003999999999, 4.692847), 4326) where cliente_id = 2188;
-- 2189: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.150818, 4.694078), 4326) where cliente_id = 2189;
-- 2190: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1515611, 4.6907626), 4326) where cliente_id = 2190;
-- 2191: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1511017, 4.691536399999999), 4326) where cliente_id = 2191;
-- 2192: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1344713, 4.680919), 4326) where cliente_id = 2192;
-- 2193: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1478593, 4.674866), 4326) where cliente_id = 2193;
-- 2194: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1399479, 4.6833154), 4326) where cliente_id = 2194;
-- 2195: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1648529, 4.6955111), 4326) where cliente_id = 2195;
-- 2196: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0915964, 4.6741905), 4326) where cliente_id = 2196;
-- 2197: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.083463, 4.603787), 4326) where cliente_id = 2197;
-- 2198: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.082037, 4.603771), 4326) where cliente_id = 2198;
-- 2199: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0823918, 4.6042412), 4326) where cliente_id = 2199;
-- 2200: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0822889, 4.6041302), 4326) where cliente_id = 2200;
-- 2201: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0849843, 4.6065168), 4326) where cliente_id = 2201;
-- 2202: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0849843, 4.6065168), 4326) where cliente_id = 2202;
-- 2203: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1339217, 4.681839300000001), 4326) where cliente_id = 2203;
-- 2204: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14690399999999, 4.667179), 4326) where cliente_id = 2204;
-- 2205: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1494144, 4.676942299999999), 4326) where cliente_id = 2205;
-- 2206: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.145375, 4.682563), 4326) where cliente_id = 2206;
-- 2207: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14151919999999, 4.6850832), 4326) where cliente_id = 2207;
-- 2208: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1135553, 4.5935431), 4326) where cliente_id = 2208;
-- 2209: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11924239999999, 4.5717567), 4326) where cliente_id = 2209;
-- 2210: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11657799999999, 4.568697), 4326) where cliente_id = 2210;
-- 2211: ROOFTOP — se movio 11.1 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1693244, 4.6220964), 4326) where cliente_id = 2211;
-- 2212: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1392572, 4.5814849), 4326) where cliente_id = 2212;
-- 2213: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1400255, 4.5784976), 4326) where cliente_id = 2213;
-- 2214: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1416563, 4.5793704), 4326) where cliente_id = 2214;
-- 2216: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0995088, 4.5734939), 4326) where cliente_id = 2216;
-- 2217: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0998738, 4.573785), 4326) where cliente_id = 2217;
-- 2218: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1267324, 4.575698399999999), 4326) where cliente_id = 2218;
-- 2219: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1278943, 4.5615169), 4326) where cliente_id = 2219;
-- 2220: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0997108, 4.696050000000001), 4326) where cliente_id = 2220;
-- 2221: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1059022, 4.6832007), 4326) where cliente_id = 2221;
-- 2222: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1111742, 4.6829965), 4326) where cliente_id = 2222;
-- 2223: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10126869999999, 4.7314079), 4326) where cliente_id = 2223;
-- 2224: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1017924, 4.7357988), 4326) where cliente_id = 2224;
-- 2225: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.114868, 4.747072), 4326) where cliente_id = 2225;
-- 2226: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11501430000001, 4.7515022), 4326) where cliente_id = 2226;
-- 2227: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1186553, 4.7522802), 4326) where cliente_id = 2227;
-- 2228: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1141547, 4.7581628), 4326) where cliente_id = 2228;
-- 2229: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.05854939999999, 4.7129101), 4326) where cliente_id = 2229;
-- 2230: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0888899, 4.7259045), 4326) where cliente_id = 2230;
-- 2231: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.121313, 4.694465), 4326) where cliente_id = 2231;
-- 2232: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1221379, 4.6952506), 4326) where cliente_id = 2232;
-- 2233: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1227274, 4.7079714), 4326) where cliente_id = 2233;
-- 2234: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13015260000002, 4.7096814), 4326) where cliente_id = 2234;
-- 2235: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12938199999999, 4.709051), 4326) where cliente_id = 2235;
-- 2236: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1095045, 4.734655099999999), 4326) where cliente_id = 2236;
-- 2237: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1096902, 4.734851), 4326) where cliente_id = 2237;
-- 2238: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10940219999999, 4.7355069), 4326) where cliente_id = 2238;
-- 2239: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10825489999999, 4.7407899), 4326) where cliente_id = 2239;
-- 2240: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.122387, 4.742540099999999), 4326) where cliente_id = 2240;
-- 2241: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0913817, 4.7287447), 4326) where cliente_id = 2241;
-- 2242: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09250399999999, 4.729182000000001), 4326) where cliente_id = 2242;
-- 2243: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0393299, 4.7466894), 4326) where cliente_id = 2243;
-- 2244: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0508609, 4.7656768), 4326) where cliente_id = 2244;
-- 2245: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0932821, 4.736743), 4326) where cliente_id = 2245;
-- 2246: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1271211, 4.6983546), 4326) where cliente_id = 2246;
-- 2247: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13148559999999, 4.7064007), 4326) where cliente_id = 2247;
-- 2248: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11090999999999, 4.702158), 4326) where cliente_id = 2248;
-- 2249: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1106884, 4.6947586), 4326) where cliente_id = 2249;
-- 2250: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0825251, 4.6301434), 4326) where cliente_id = 2250;
-- 2251: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0733157, 4.6394307), 4326) where cliente_id = 2251;
-- 2252: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.06534100000002, 4.64739), 4326) where cliente_id = 2252;
-- 2253: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0671354, 4.644485299999999), 4326) where cliente_id = 2253;
-- 2254: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.102606, 4.747311), 4326) where cliente_id = 2254;
-- 2255: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12937289999999, 4.740394999999999), 4326) where cliente_id = 2255;
-- 2256: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1164902, 4.712026799999999), 4326) where cliente_id = 2256;
-- 2257: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1092894, 4.703001599999999), 4326) where cliente_id = 2257;
-- 2258: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1261294, 4.6962227), 4326) where cliente_id = 2258;
-- 2259: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.095562, 4.738055999999999), 4326) where cliente_id = 2259;
-- 2260: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09482899999999, 4.736768), 4326) where cliente_id = 2260;
-- 2261: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0636196, 4.6398673), 4326) where cliente_id = 2261;
-- 2262: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.051777, 4.6671078), 4326) where cliente_id = 2262;
-- 2263: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.076433, 4.6224638), 4326) where cliente_id = 2263;
-- 2264: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0730497, 4.6281561), 4326) where cliente_id = 2264;
-- 2265: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12594969999999, 4.5738426), 4326) where cliente_id = 2265;
-- 2266: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1013298, 4.7556802), 4326) where cliente_id = 2266;
-- 2267: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.102322, 4.730629), 4326) where cliente_id = 2267;
-- 2268: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.054169, 4.713136), 4326) where cliente_id = 2268;
-- 2269: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1231561, 4.715863199999999), 4326) where cliente_id = 2269;
-- 2270: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11412039999999, 4.7060916), 4326) where cliente_id = 2270;
-- 2271: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1146969, 4.707345999999999), 4326) where cliente_id = 2271;
-- 2272: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0559075, 4.7201734), 4326) where cliente_id = 2272;
-- 2273: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07101, 4.645841), 4326) where cliente_id = 2273;
-- 2274: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0470787, 4.6891736), 4326) where cliente_id = 2274;
-- 2275: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0304355, 4.697670599999999), 4326) where cliente_id = 2275;
-- 2276: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.141781, 4.602716), 4326) where cliente_id = 2276;
-- 2277: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10104299999999, 4.742821999999999), 4326) where cliente_id = 2277;
-- 2278: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2257058, 4.712241199999999), 4326) where cliente_id = 2278;
-- 2279: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.097747, 4.674957), 4326) where cliente_id = 2279;
-- 2280: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.4674306, 4.7607208), 4326) where cliente_id = 2280;
-- 2281: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2450727, 4.7316652), 4326) where cliente_id = 2281;
-- 2282: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.060169, 4.6833879), 4326) where cliente_id = 2282;
-- 2283: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.46532479999999, 4.7612873), 4326) where cliente_id = 2283;
-- 2284: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.465279, 4.7613916), 4326) where cliente_id = 2284;
-- 2285: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3579067, 4.3433215), 4326) where cliente_id = 2285;
-- 2286: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.05584999999999, 4.855291999999999), 4326) where cliente_id = 2286;
-- 2288: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1635464, 4.626168499999999), 4326) where cliente_id = 2288;
-- 2289: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11719, 4.6685775), 4326) where cliente_id = 2289;
-- 2290: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1755773, 4.6077989), 4326) where cliente_id = 2290;
-- 2291: GEOMETRIC_CENTER — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0777969, 4.5809318), 4326) where cliente_id = 2291;
-- 2292: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11778939999999, 4.5149646), 4326) where cliente_id = 2292;
-- 2293: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.27659179999999, 4.734981299999999), 4326) where cliente_id = 2293;
-- 2294: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.16594100000002, 4.625388), 4326) where cliente_id = 2294;
-- 2295: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1360566, 4.6111363), 4326) where cliente_id = 2295;
-- 2296: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10112339999999, 4.742482), 4326) where cliente_id = 2296;
-- 2297: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.16672319999999, 4.612391), 4326) where cliente_id = 2297;
-- 2298: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13233369999999, 4.623699999999999), 4326) where cliente_id = 2298;
-- 2299: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.154372, 4.575832999999999), 4326) where cliente_id = 2299;
-- 2301: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1460797, 4.5673163), 4326) where cliente_id = 2301;
-- 2302: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.35070720000002, 5.5619239), 4326) where cliente_id = 2302;
-- 2303: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.028092, 5.821911999999999), 4326) where cliente_id = 2303;
-- 2304: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.366592, 5.533005999999999), 4326) where cliente_id = 2304;
-- 2305: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1359849, 4.6426561), 4326) where cliente_id = 2305;
-- 2306: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1893954, 4.5952151), 4326) where cliente_id = 2306;
-- 2307: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1197192, 4.5231973), 4326) where cliente_id = 2307;
-- 2308: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.21078560000001, 4.713862199999999), 4326) where cliente_id = 2308;
-- 2309: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2174325, 4.7259901), 4326) where cliente_id = 2309;
-- 2310: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.38487099999999, 4.329359999999999), 4326) where cliente_id = 2310;
-- 2312: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.21379999999999, 4.7210161), 4326) where cliente_id = 2312;
-- 2313: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1158408, 4.600162399999999), 4326) where cliente_id = 2313;
-- 2314: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1654648, 4.5885171), 4326) where cliente_id = 2314;
-- 2315: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0890481, 4.688273300000001), 4326) where cliente_id = 2315;
-- 2316: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1422877, 4.7122383), 4326) where cliente_id = 2316;
-- 2317: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.81792589999999, 5.613320499999999), 4326) where cliente_id = 2317;
-- 2318: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.8234064, 5.6136287), 4326) where cliente_id = 2318;
-- 2319: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12682240000001, 4.6186842), 4326) where cliente_id = 2319;
-- 2320: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.200383, 4.5904435), 4326) where cliente_id = 2320;
-- 2321: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.35195019999999, 4.813346), 4326) where cliente_id = 2321;
-- 2322: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1428214, 4.6684906), 4326) where cliente_id = 2322;
-- 2323: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09868490000001, 4.688695300000001), 4326) where cliente_id = 2323;
-- 2324: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0997027, 4.7482726), 4326) where cliente_id = 2324;
-- 2325: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12755620000001, 4.5977023), 4326) where cliente_id = 2325;
-- 2326: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0760177, 4.698413299999999), 4326) where cliente_id = 2326;
-- 2327: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.068586, 4.6384874), 4326) where cliente_id = 2327;
-- 2328: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.82051609999999, 5.609670899999999), 4326) where cliente_id = 2328;
-- 2329: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1017045, 4.643242799999999), 4326) where cliente_id = 2329;
-- 2330: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.06922089999999, 4.6713897), 4326) where cliente_id = 2330;
-- 2332: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.375513, 5.51443), 4326) where cliente_id = 2332;
-- 2333: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0736573, 4.6704515), 4326) where cliente_id = 2333;
-- 2334: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1031457, 4.712538299999999), 4326) where cliente_id = 2334;
-- 2335: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1148623, 4.5458639), 4326) where cliente_id = 2335;
-- 2336: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.142955, 4.686773000000001), 4326) where cliente_id = 2336;
-- 2337: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2768656, 4.735957), 4326) where cliente_id = 2337;
-- 2338: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14801849999999, 4.5639667), 4326) where cliente_id = 2338;
-- 2339: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1997399, 4.628309), 4326) where cliente_id = 2339;
-- 2340: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1283626, 4.5638074), 4326) where cliente_id = 2340;
-- 2341: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1304408, 4.7099376), 4326) where cliente_id = 2341;
-- 2343: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2095439, 4.7085588), 4326) where cliente_id = 2343;
-- 2344: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0071213, 5.025601), 4326) where cliente_id = 2344;
-- 2345: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11341089999999, 4.5160202), 4326) where cliente_id = 2345;
-- 2346: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13960879999999, 4.5829751), 4326) where cliente_id = 2346;
-- 2347: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10131, 4.7427887), 4326) where cliente_id = 2347;
-- 2348: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13944099999999, 4.716756), 4326) where cliente_id = 2348;
-- 2349: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07817899999999, 4.681754), 4326) where cliente_id = 2349;
-- 2350: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0650692, 4.686370399999999), 4326) where cliente_id = 2350;
-- 2351: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1135705, 4.6804758), 4326) where cliente_id = 2351;
-- 2352: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1176261, 4.7060517), 4326) where cliente_id = 2352;
-- 2354: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0425271, 4.7464099), 4326) where cliente_id = 2354;
-- 2355: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.091405, 4.5352814), 4326) where cliente_id = 2355;
-- 2356: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1595549, 4.651517999999999), 4326) where cliente_id = 2356;
-- 2357: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12751349999999, 4.6650466), 4326) where cliente_id = 2357;
-- 2358: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.027182, 4.737523899999999), 4326) where cliente_id = 2358;
-- 2359: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12755820000001, 4.5847124), 4326) where cliente_id = 2359;
-- 2360: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.22820899999999, 4.706268), 4326) where cliente_id = 2360;
-- 2361: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.122114, 4.568613), 4326) where cliente_id = 2361;
-- 2362: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.06659119999999, 4.72275), 4326) where cliente_id = 2362;
-- 2363: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1578251, 4.5999474), 4326) where cliente_id = 2363;
-- 2365: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.0276512, 5.8243448), 4326) where cliente_id = 2365;
-- 2366: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1394679, 4.641333899999999), 4326) where cliente_id = 2366;
-- 2367: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0727764, 4.6650695), 4326) where cliente_id = 2367;
-- 2369: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.17956099999999, 4.603125), 4326) where cliente_id = 2369;
-- 2370: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1589364, 4.5996127), 4326) where cliente_id = 2370;
-- 2371: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.931355, 5.716042), 4326) where cliente_id = 2371;
-- 2372: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3632465, 4.3346372), 4326) where cliente_id = 2372;
-- 2373: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.92763649999999, 5.720512299999999), 4326) where cliente_id = 2373;
-- 2374: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.20168319999999, 4.5809399), 4326) where cliente_id = 2374;
-- 2375: ROOFTOP — se movio 11.1 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1693244, 4.6220964), 4326) where cliente_id = 2375;
-- 2376: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.128712, 4.5845774), 4326) where cliente_id = 2376;
-- 2378: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.06246039999999, 4.651453399999999), 4326) where cliente_id = 2378;
-- 2379: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0544595, 4.6711097), 4326) where cliente_id = 2379;
-- 2380: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.15623889999999, 4.587508), 4326) where cliente_id = 2380;
-- 2381: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1061021, 4.6832385), 4326) where cliente_id = 2381;
-- 2382: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.36613720000001, 5.5338468), 4326) where cliente_id = 2382;
-- 2383: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10184509999999, 4.6924047), 4326) where cliente_id = 2383;
-- 2384: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0633881, 4.7451012), 4326) where cliente_id = 2384;
-- 2385: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.9377571, 5.712987699999999), 4326) where cliente_id = 2385;
-- 2386: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2378703, 4.529584499999999), 4326) where cliente_id = 2386;
-- 2388: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1255673, 4.572589799999999), 4326) where cliente_id = 2388;
-- 2389: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11962299999999, 4.747419), 4326) where cliente_id = 2389;
-- 2390: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09961040000002, 4.6726884), 4326) where cliente_id = 2390;
-- 2391: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09334679999999, 4.685118399999999), 4326) where cliente_id = 2391;
-- 2393: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.3674087, 5.533485300000001), 4326) where cliente_id = 2393;
-- 2394: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.160518, 4.608038), 4326) where cliente_id = 2394;
-- 2395: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1011106, 4.707023599999999), 4326) where cliente_id = 2395;
-- 2396: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.102762, 4.584201), 4326) where cliente_id = 2396;
-- 2397: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1127632, 4.5120688), 4326) where cliente_id = 2397;
-- 2398: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13559010000002, 4.6761865), 4326) where cliente_id = 2398;
-- 2399: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1399112, 4.5506004), 4326) where cliente_id = 2399;
-- 2400: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0635179, 4.6339587), 4326) where cliente_id = 2400;
-- 2401: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.063357, 4.655202099999999), 4326) where cliente_id = 2401;
-- 2402: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.115612, 4.7517637), 4326) where cliente_id = 2402;
-- 2404: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.19944029999999, 4.5917772), 4326) where cliente_id = 2404;
-- 2405: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0992839, 4.4984345), 4326) where cliente_id = 2405;
-- 2409: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1110242, 4.6927306), 4326) where cliente_id = 2409;
-- 2410: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.02264199999999, 5.823150999999999), 4326) where cliente_id = 2410;
-- 2411: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0978291, 4.5578632), 4326) where cliente_id = 2411;
-- 2412: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.086623, 4.539903), 4326) where cliente_id = 2412;
-- 2413: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1020121, 4.7409101), 4326) where cliente_id = 2413;
-- 2414: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1526453, 4.6202495), 4326) where cliente_id = 2414;
-- 2416: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.16673899999999, 4.6961959), 4326) where cliente_id = 2416;
-- 2417: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0647032, 4.6533274), 4326) where cliente_id = 2417;
-- 2418: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09750559999999, 4.675081899999999), 4326) where cliente_id = 2418;
-- 2419: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.080006, 4.6048011), 4326) where cliente_id = 2419;
-- 2420: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.9264912, 5.720019), 4326) where cliente_id = 2420;
-- 2421: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.3663808, 5.533640699999999), 4326) where cliente_id = 2421;
-- 2422: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1595261, 4.6149122), 4326) where cliente_id = 2422;
-- 2423: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12758099999999, 4.58216), 4326) where cliente_id = 2423;
-- 2424: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0697309, 4.6566008), 4326) where cliente_id = 2424;
-- 2425: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1248969, 4.5753603), 4326) where cliente_id = 2425;
-- 2426: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11986399999999, 4.617782), 4326) where cliente_id = 2426;
-- 2427: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08605949999999, 4.6808799), 4326) where cliente_id = 2427;
-- 2428: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0802992, 4.6691625), 4326) where cliente_id = 2428;
-- 2429: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1375577, 4.5808274), 4326) where cliente_id = 2429;
-- 2430: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1385505, 4.7122814), 4326) where cliente_id = 2430;
-- 2432: GEOMETRIC_CENTER — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0777969, 4.5809318), 4326) where cliente_id = 2432;
-- 2433: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.111706, 4.747249), 4326) where cliente_id = 2433;
-- 2434: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0731097, 4.6758896), 4326) where cliente_id = 2434;
-- 2435: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09879959999999, 4.6891875), 4326) where cliente_id = 2435;
-- 2437: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.147742, 4.5487642), 4326) where cliente_id = 2437;
-- 2438: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0994147, 4.7475686), 4326) where cliente_id = 2438;
-- 2440: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.36199959999999, 5.5242018), 4326) where cliente_id = 2440;
-- 2441: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0648178, 4.651600699999999), 4326) where cliente_id = 2441;
-- 2443: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10121, 4.598907), 4326) where cliente_id = 2443;
-- 2444: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1256842, 4.6433841), 4326) where cliente_id = 2444;
-- 2445: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1048625, 4.503853299999999), 4326) where cliente_id = 2445;
-- 2446: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0528471, 4.7162994), 4326) where cliente_id = 2446;
-- 2447: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14107249999999, 4.7108646), 4326) where cliente_id = 2447;
-- 2450: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1020084, 4.7354528), 4326) where cliente_id = 2450;
-- 2451: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.045751, 5.823975), 4326) where cliente_id = 2451;
-- 2452: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0807004, 4.6695582), 4326) where cliente_id = 2452;
-- 2453: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.115573, 5.7773369), 4326) where cliente_id = 2453;
-- 2454: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.36744019999999, 5.5175845), 4326) where cliente_id = 2454;
-- 2455: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1332551, 4.5999281), 4326) where cliente_id = 2455;
-- 2456: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.05259939999999, 4.7164277), 4326) where cliente_id = 2456;
-- 2457: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12530679999999, 4.570747), 4326) where cliente_id = 2457;
-- 2458: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0994367, 4.6882931), 4326) where cliente_id = 2458;
-- 2459: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.02795809999999, 4.758747899999999), 4326) where cliente_id = 2459;
-- 2460: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.230083, 4.569878999999999), 4326) where cliente_id = 2460;
-- 2461: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1404766, 4.676800699999999), 4326) where cliente_id = 2461;
-- 2462: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.095709, 4.75637), 4326) where cliente_id = 2462;
-- 2463: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1582416, 4.6117291), 4326) where cliente_id = 2463;
-- 2464: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14844599999999, 4.5488906), 4326) where cliente_id = 2464;
-- 2465: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.149412, 4.6244124), 4326) where cliente_id = 2465;
-- 2466: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0710129, 4.597391), 4326) where cliente_id = 2466;
-- 2467: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.05436089999999, 4.674141), 4326) where cliente_id = 2467;
-- 2468: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1071111, 4.705279), 4326) where cliente_id = 2468;
-- 2469: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1000291, 4.690032), 4326) where cliente_id = 2469;
-- 2470: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2157557, 4.579894599999999), 4326) where cliente_id = 2470;
-- 2471: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0804096, 4.6019258), 4326) where cliente_id = 2471;
-- 2472: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.9323772, 5.7166568), 4326) where cliente_id = 2472;
-- 2473: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.0345155, 5.82398), 4326) where cliente_id = 2473;
-- 2474: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.123143, 4.571362), 4326) where cliente_id = 2474;
-- 2475: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1494948, 4.6203063), 4326) where cliente_id = 2475;
-- 2476: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1494948, 4.6203063), 4326) where cliente_id = 2476;
-- 2477: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14514249999999, 4.6115045), 4326) where cliente_id = 2477;
-- 2478: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1057557, 4.5779663), 4326) where cliente_id = 2478;
-- 2480: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.098511, 4.69851), 4326) where cliente_id = 2480;
-- 2481: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09662469999999, 4.6871019), 4326) where cliente_id = 2481;
-- 2482: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.125407, 4.571766), 4326) where cliente_id = 2482;
-- 2483: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.125738, 4.572395999999999), 4326) where cliente_id = 2483;
-- 2484: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1307893, 4.644674999999999), 4326) where cliente_id = 2484;
-- 2485: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1090684, 4.6318423), 4326) where cliente_id = 2485;
-- 2487: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.119328, 4.508543), 4326) where cliente_id = 2487;
-- 2488: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.3624075, 5.5418415), 4326) where cliente_id = 2488;
-- 2489: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1028907, 4.743078300000001), 4326) where cliente_id = 2489;
-- 2490: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.05245099999999, 4.699255), 4326) where cliente_id = 2490;
-- 2491: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.068604, 4.6600888), 4326) where cliente_id = 2491;
-- 2492: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.0330796, 5.8289938), 4326) where cliente_id = 2492;
-- 2493: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.0231264, 5.822892299999999), 4326) where cliente_id = 2493;
-- 2494: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1133911, 4.505717), 4326) where cliente_id = 2494;
-- 2496: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.097267, 4.689605999999999), 4326) where cliente_id = 2496;
-- 2497: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09707759999999, 4.5456514), 4326) where cliente_id = 2497;
-- 2498: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.9321118, 5.7197035), 4326) where cliente_id = 2498;
-- 2499: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.16282079999999, 4.5736191), 4326) where cliente_id = 2499;
-- 2500: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1289134, 4.6212811), 4326) where cliente_id = 2500;
-- 2501: GEOMETRIC_CENTER — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0777969, 4.5809318), 4326) where cliente_id = 2501;
-- 2502: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08479960000001, 4.6126713), 4326) where cliente_id = 2502;
-- 2503: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1330591, 4.6177234), 4326) where cliente_id = 2503;
-- 2504: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2360351, 4.5298381), 4326) where cliente_id = 2504;
-- 2505: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.3652072, 5.5329586), 4326) where cliente_id = 2505;
-- 2509: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.087941, 4.586668), 4326) where cliente_id = 2509;
-- 2510: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.119981, 4.747548), 4326) where cliente_id = 2510;
-- 2511: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13944099999999, 4.716756), 4326) where cliente_id = 2511;
-- 2512: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.147423, 4.674764), 4326) where cliente_id = 2512;
-- 2513: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1050791, 4.7051238), 4326) where cliente_id = 2513;
-- 2514: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0770842, 4.6978158), 4326) where cliente_id = 2514;
-- 2515: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07694719999999, 4.6993469), 4326) where cliente_id = 2515;
-- 2516: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.114468, 4.578081), 4326) where cliente_id = 2516;
-- 2517: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.077192, 4.698189999999999), 4326) where cliente_id = 2517;
-- 2518: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0983577, 4.6897512), 4326) where cliente_id = 2518;
-- 2519: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1082689, 4.5766715), 4326) where cliente_id = 2519;
-- 2520: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1118425, 4.678097200000001), 4326) where cliente_id = 2520;
-- 2522: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.077398, 4.6924739), 4326) where cliente_id = 2522;
-- 2523: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1116907, 4.7425107), 4326) where cliente_id = 2523;
-- 2524: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1126046, 4.7265235), 4326) where cliente_id = 2524;
-- 2525: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1170285, 4.697238), 4326) where cliente_id = 2525;
-- 2526: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0461354, 4.6892868), 4326) where cliente_id = 2526;
-- 2527: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0850555, 4.6491), 4326) where cliente_id = 2527;
-- 2528: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.094039, 4.70934), 4326) where cliente_id = 2528;
-- 2529: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.136833, 4.712472), 4326) where cliente_id = 2529;
-- 2530: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08466380000002, 4.609278499999999), 4326) where cliente_id = 2530;
-- 2531: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1280526, 4.581108599999999), 4326) where cliente_id = 2531;
-- 2532: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1894669, 4.594857999999999), 4326) where cliente_id = 2532;
-- 2533: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0975541, 4.6887553), 4326) where cliente_id = 2533;
-- 2534: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0794279, 4.5909764), 4326) where cliente_id = 2534;
-- 2535: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3518941, 4.8082022), 4326) where cliente_id = 2535;
-- 2536: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3586693, 4.8118384), 4326) where cliente_id = 2536;
-- 2538: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.35195019999999, 4.813346), 4326) where cliente_id = 2538;
-- 2539: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1078114, 4.6920519), 4326) where cliente_id = 2539;
-- 2540: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.062928, 4.673511), 4326) where cliente_id = 2540;
-- 2541: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.81584149999999, 5.3104927), 4326) where cliente_id = 2541;
-- 2542: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.812214, 5.307249), 4326) where cliente_id = 2542;
-- 2543: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.26654049999999, 4.8520942), 4326) where cliente_id = 2543;
-- 2544: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2095207, 4.705529299999999), 4326) where cliente_id = 2544;
-- 2545: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1048228, 4.7103799), 4326) where cliente_id = 2545;
-- 2546: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.36360839999999, 4.3336346), 4326) where cliente_id = 2546;
-- 2547: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.9301558, 5.7063329), 4326) where cliente_id = 2547;
-- 2548: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.19557809999999, 4.575948599999999), 4326) where cliente_id = 2548;
-- 2549: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.813502, 5.307923000000001), 4326) where cliente_id = 2549;
-- 2550: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.813577, 5.307459), 4326) where cliente_id = 2550;
-- 2552: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.36718599999999, 4.335623), 4326) where cliente_id = 2552;
-- 2553: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.46464, 4.762332), 4326) where cliente_id = 2553;
-- 2554: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2618536, 4.732350100000001), 4326) where cliente_id = 2554;
-- 2555: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13767210000002, 4.6206784), 4326) where cliente_id = 2555;
-- 2556: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2174325, 4.7259901), 4326) where cliente_id = 2556;
-- 2557: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3441503, 4.8079135), 4326) where cliente_id = 2557;
-- 2558: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3516509, 4.8124857), 4326) where cliente_id = 2558;
-- 2559: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.198373, 4.59113), 4326) where cliente_id = 2559;
-- 2561: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3533329, 4.8140203), 4326) where cliente_id = 2561;
-- 2562: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.4669491, 4.7609452), 4326) where cliente_id = 2562;
-- 2563: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.342151, 4.810379999999999), 4326) where cliente_id = 2563;
-- 2564: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.4661481, 4.7611101), 4326) where cliente_id = 2564;
-- 2565: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.4632036, 4.7595506), 4326) where cliente_id = 2565;
-- 2566: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.098218, 4.746017999999999), 4326) where cliente_id = 2566;
-- 2567: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.997689, 5.025151000000001), 4326) where cliente_id = 2567;
-- 2568: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.81848500000001, 5.308219999999999), 4326) where cliente_id = 2568;
-- 2569: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.81432649999999, 5.3046068), 4326) where cliente_id = 2569;
-- 2570: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.81333579999999, 5.3079994), 4326) where cliente_id = 2570;
-- 2571: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.8139431, 5.3070843), 4326) where cliente_id = 2571;
-- 2572: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.4619592, 4.7590819), 4326) where cliente_id = 2572;
-- 2573: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.365135, 4.341095999999999), 4326) where cliente_id = 2573;
-- 2574: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.361362, 4.351761), 4326) where cliente_id = 2574;
-- 2575: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.3668768, 5.5157409), 4326) where cliente_id = 2575;
-- 2576: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10278199999999, 4.5842219), 4326) where cliente_id = 2576;
-- 2577: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1145931, 4.6256194), 4326) where cliente_id = 2577;
-- 2579: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.41497020000001, 4.271156899999999), 4326) where cliente_id = 2579;
-- 2580: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0425271, 4.7464099), 4326) where cliente_id = 2580;
-- 2581: GEOMETRIC_CENTER — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0777969, 4.5809318), 4326) where cliente_id = 2581;
-- 2582: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10054269999999, 4.8069635), 4326) where cliente_id = 2582;
-- 2583: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.069047, 4.695879), 4326) where cliente_id = 2583;
-- 2584: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0712647, 4.6741847), 4326) where cliente_id = 2584;
-- 2585: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.06009379999999, 4.665174899999999), 4326) where cliente_id = 2585;
-- 2586: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2626648, 4.7324855), 4326) where cliente_id = 2586;
-- 2587: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13327509999999, 4.5648298), 4326) where cliente_id = 2587;
-- 2588: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.815485, 5.612904899999999), 4326) where cliente_id = 2588;
-- 2590: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.81663499999999, 5.6118853), 4326) where cliente_id = 2590;
-- 2591: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.46359439999999, 4.763062), 4326) where cliente_id = 2591;
-- 2592: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.81878240000002, 5.308955999999999), 4326) where cliente_id = 2592;
-- 2593: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.24728999999999, 4.726117), 4326) where cliente_id = 2593;
-- 2594: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.35072199999999, 4.814185999999999), 4326) where cliente_id = 2594;
-- 2595: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0233506, 4.9182108), 4326) where cliente_id = 2595;
-- 2596: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.27659179999999, 4.734981299999999), 4326) where cliente_id = 2596;
-- 2597: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.466211, 4.760586), 4326) where cliente_id = 2597;
-- 2598: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2596887, 4.735316699999999), 4326) where cliente_id = 2598;
-- 2599: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0031839, 5.033650199999999), 4326) where cliente_id = 2599;
-- 2600: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.8120689, 5.311251), 4326) where cliente_id = 2600;
-- 2601: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1044105, 4.80764), 4326) where cliente_id = 2601;
-- 2602: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.05730199999999, 4.8594696), 4326) where cliente_id = 2602;
-- 2603: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1382639, 4.5908155), 4326) where cliente_id = 2603;
-- 2604: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0520567, 4.864982299999999), 4326) where cliente_id = 2604;
-- 2605: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2283209, 4.717464), 4326) where cliente_id = 2605;
-- 2607: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3523608, 4.8113421), 4326) where cliente_id = 2607;
-- 2608: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1828077, 4.609196499999999), 4326) where cliente_id = 2608;
-- 2609: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.814387, 5.611535), 4326) where cliente_id = 2609;
-- 2610: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0014674, 5.0182873), 4326) where cliente_id = 2610;
-- 2612: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.4639303, 4.7636104), 4326) where cliente_id = 2612;
-- 2613: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.8149133, 5.3037956), 4326) where cliente_id = 2613;
-- 2615: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12634919999999, 4.6153438), 4326) where cliente_id = 2615;
-- 2616: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1022991, 4.7473642), 4326) where cliente_id = 2616;
-- 2617: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1227676, 4.556069), 4326) where cliente_id = 2617;
-- 2618: GEOMETRIC_CENTER — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3397516, 4.791489), 4326) where cliente_id = 2618;
-- 2620: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.8101983, 5.3106093), 4326) where cliente_id = 2620;
-- 2621: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.151978, 5.371605), 4326) where cliente_id = 2621;
-- 2622: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.46532479999999, 4.7612873), 4326) where cliente_id = 2622;
-- 2623: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.004711, 5.025242), 4326) where cliente_id = 2623;
-- 2624: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.81210229999999, 5.3069557), 4326) where cliente_id = 2624;
-- 2625: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0041792, 5.0314478), 4326) where cliente_id = 2625;
-- 2626: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0070207, 5.023206099999999), 4326) where cliente_id = 2626;
-- 2627: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.81533499999999, 5.3128043), 4326) where cliente_id = 2627;
-- 2628: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13015, 4.602903899999999), 4326) where cliente_id = 2628;
-- 2629: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0595721, 4.8526957), 4326) where cliente_id = 2629;
-- 2630: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1368696, 4.5916102), 4326) where cliente_id = 2630;
-- 2631: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.02742529999999, 4.765511399999999), 4326) where cliente_id = 2631;
-- 2632: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.35070720000002, 5.5619239), 4326) where cliente_id = 2632;
-- 2633: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.219297, 4.712930699999999), 4326) where cliente_id = 2633;
-- 2635: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3350525, 4.7949094), 4326) where cliente_id = 2635;
-- 2636: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2639689, 4.7333893), 4326) where cliente_id = 2636;
-- 2637: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0986102, 4.713641099999999), 4326) where cliente_id = 2637;
-- 2638: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.8130039, 5.3059528), 4326) where cliente_id = 2638;
-- 2640: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.35433429999999, 4.808888), 4326) where cliente_id = 2640;
-- 2641: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.4642411, 4.761550400000001), 4326) where cliente_id = 2641;
-- 2643: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1244705, 4.5705639), 4326) where cliente_id = 2643;
-- 2644: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0529663, 4.716292900000001), 4326) where cliente_id = 2644;
-- 2645: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.089186, 4.7260225), 4326) where cliente_id = 2645;
-- 2646: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.35070720000002, 5.5619239), 4326) where cliente_id = 2646;
-- 2647: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0003294, 5.0183008), 4326) where cliente_id = 2647;
-- 2648: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3545669, 4.808748), 4326) where cliente_id = 2648;
-- 2649: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1119195, 4.6169706), 4326) where cliente_id = 2649;
-- 2651: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.81840129999999, 5.3095507), 4326) where cliente_id = 2651;
-- 2652: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.099055, 4.811999), 4326) where cliente_id = 2652;
-- 2654: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0539538, 4.8604063), 4326) where cliente_id = 2654;
-- 2655: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1082086, 4.594225499999999), 4326) where cliente_id = 2655;
-- 2656: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1450219, 4.6674409), 4326) where cliente_id = 2656;
-- 2657: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.4158434, 4.2714842), 4326) where cliente_id = 2657;
-- 2658: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3633292, 4.3454197), 4326) where cliente_id = 2658;
-- 2659: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.22841989999999, 4.7198437), 4326) where cliente_id = 2659;
-- 2660: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1480268, 4.6837124), 4326) where cliente_id = 2660;
-- 2662: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0322302, 4.736410999999999), 4326) where cliente_id = 2662;
-- 2663: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.02257469999999, 4.9207207), 4326) where cliente_id = 2663;
-- 2664: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.8150708, 5.3061435), 4326) where cliente_id = 2664;
-- 2665: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.817897, 5.613629), 4326) where cliente_id = 2665;
-- 2666: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08087510000001, 4.6736786), 4326) where cliente_id = 2666;
-- 2667: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.18257059999999, 4.6090386), 4326) where cliente_id = 2667;
-- 2668: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0353356, 4.7651467), 4326) where cliente_id = 2668;
-- 2669: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0887485, 4.6095656), 4326) where cliente_id = 2669;
-- 2670: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1122822, 4.6933766), 4326) where cliente_id = 2670;
-- 2671: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.821377, 5.614255), 4326) where cliente_id = 2671;
-- 2672: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.0353336, 5.824453), 4326) where cliente_id = 2672;
-- 2674: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2375309, 4.575091599999999), 4326) where cliente_id = 2674;
-- 2675: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1128961, 4.7260041), 4326) where cliente_id = 2675;
-- 2677: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09760299999999, 4.712604), 4326) where cliente_id = 2677;
-- 2678: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.36537009999999, 4.3420098), 4326) where cliente_id = 2678;
-- 2679: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.4160362, 4.2723056), 4326) where cliente_id = 2679;
-- 2680: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2274757, 4.7180073), 4326) where cliente_id = 2680;
-- 2681: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2735351, 4.736499999999999), 4326) where cliente_id = 2681;
-- 2684: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.996938, 5.020135), 4326) where cliente_id = 2684;
-- 2686: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.464676, 4.762665), 4326) where cliente_id = 2686;
-- 2687: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.9951269, 5.0253276), 4326) where cliente_id = 2687;
-- 2688: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0639491, 4.6352758), 4326) where cliente_id = 2688;
-- 2689: GEOMETRIC_CENTER — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0670334, 4.870838099999999), 4326) where cliente_id = 2689;
-- 2690: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3537952, 4.8098123), 4326) where cliente_id = 2690;
-- 2691: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0321869, 4.741031), 4326) where cliente_id = 2691;
-- 2692: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1146827, 4.715616499999999), 4326) where cliente_id = 2692;
-- 2693: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.199119, 4.7088485), 4326) where cliente_id = 2693;
-- 2694: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2189556, 4.7101729), 4326) where cliente_id = 2694;
-- 2695: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.019224, 4.920592), 4326) where cliente_id = 2695;
-- 2696: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07447479999999, 4.637531399999999), 4326) where cliente_id = 2696;
-- 2697: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10090339999999, 4.807353), 4326) where cliente_id = 2697;
-- 2698: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0653483, 4.6698615), 4326) where cliente_id = 2698;
-- 2699: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.11562649999999, 5.777450399999999), 4326) where cliente_id = 2699;
-- 2700: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.19176780000001, 4.5955489), 4326) where cliente_id = 2700;
-- 2701: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07455, 4.655222999999999), 4326) where cliente_id = 2701;
-- 2702: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1252038, 4.5705222), 4326) where cliente_id = 2702;
-- 2703: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.00115989999999, 5.0278471), 4326) where cliente_id = 2703;
-- 2704: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12611749999999, 4.5719534), 4326) where cliente_id = 2704;
-- 2705: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.125207, 4.570552999999999), 4326) where cliente_id = 2705;
-- 2706: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0472247, 4.7202834), 4326) where cliente_id = 2706;
-- 2707: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.081879, 4.5663189), 4326) where cliente_id = 2707;
-- 2708: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.125418, 4.572128), 4326) where cliente_id = 2708;
-- 2709: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.8139431, 5.3070843), 4326) where cliente_id = 2709;
-- 2710: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.817076, 5.304641000000001), 4326) where cliente_id = 2710;
-- 2711: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0650529, 4.6286349), 4326) where cliente_id = 2711;
-- 2712: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0445792, 4.8654642), 4326) where cliente_id = 2712;
-- 2713: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0495868, 4.6983555), 4326) where cliente_id = 2713;
-- 2714: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.35400899999999, 4.809984), 4326) where cliente_id = 2714;
-- 2715: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.8182422, 5.307894), 4326) where cliente_id = 2715;
-- 2716: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1285475, 4.5972072), 4326) where cliente_id = 2716;
-- 2717: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.8549644, 5.2479931), 4326) where cliente_id = 2717;
-- 2718: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.8127149, 5.3121428), 4326) where cliente_id = 2718;
-- 2719: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.3666154, 5.518730199999999), 4326) where cliente_id = 2719;
-- 2720: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0199286, 4.9244607), 4326) where cliente_id = 2720;
-- 2721: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.125207, 4.571816999999999), 4326) where cliente_id = 2721;
-- 2722: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3572303, 4.812163), 4326) where cliente_id = 2722;
-- 2723: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.348431, 4.805167000000001), 4326) where cliente_id = 2723;
-- 2724: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.127817, 4.7001441), 4326) where cliente_id = 2724;
-- 2725: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3429321, 4.8099615), 4326) where cliente_id = 2725;
-- 2726: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.131901, 5.002749), 4326) where cliente_id = 2726;
-- 2727: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.094039, 4.70934), 4326) where cliente_id = 2727;
-- 2728: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.04560029999999, 4.9206971), 4326) where cliente_id = 2728;
-- 2729: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0561633, 4.8683986), 4326) where cliente_id = 2729;
-- 2732: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.3662074, 5.5344278), 4326) where cliente_id = 2732;
-- 2733: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.3481018, 5.535809899999999), 4326) where cliente_id = 2733;
-- 2734: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.22428579999999, 4.575057999999999), 4326) where cliente_id = 2734;
-- 2735: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1274679, 4.615266), 4326) where cliente_id = 2735;
-- 2736: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14334819999999, 4.6698119), 4326) where cliente_id = 2736;
-- 2737: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.224722, 4.590107), 4326) where cliente_id = 2737;
-- 2740: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0740155, 4.738813899999999), 4326) where cliente_id = 2740;
-- 2742: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.8727571, 4.991009099999999), 4326) where cliente_id = 2742;
-- 2743: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.91808859999999, 5.7356998), 4326) where cliente_id = 2743;
-- 2744: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0987142, 4.6720218), 4326) where cliente_id = 2744;
-- 2745: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0976699, 4.6888439), 4326) where cliente_id = 2745;
-- 2746: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10533819999999, 4.6951677), 4326) where cliente_id = 2746;
-- 2747: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10121, 4.598907), 4326) where cliente_id = 2747;
-- 2749: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1228316, 4.6152798), 4326) where cliente_id = 2749;
-- 2750: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1053632, 4.6695765), 4326) where cliente_id = 2750;
-- 2751: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1080727, 4.8060563), 4326) where cliente_id = 2751;
-- 2752: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0776798, 4.6046535), 4326) where cliente_id = 2752;
-- 2753: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.984405, 5.025348699999999), 4326) where cliente_id = 2753;
-- 2754: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.096077, 4.697973), 4326) where cliente_id = 2754;
-- 2755: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1687571, 4.6085501), 4326) where cliente_id = 2755;
-- 2757: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0052874, 5.0239221), 4326) where cliente_id = 2757;
-- 2758: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0648715, 4.8556482), 4326) where cliente_id = 2758;
-- 2759: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.21829, 4.712569999999999), 4326) where cliente_id = 2759;
-- 2760: GEOMETRIC_CENTER — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.050189, 5.8295434), 4326) where cliente_id = 2760;
-- 2761: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.20913999999999, 4.71701), 4326) where cliente_id = 2761;
-- 2762: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0734325, 4.6360071), 4326) where cliente_id = 2762;
-- 2763: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1143848, 4.6113998), 4326) where cliente_id = 2763;
-- 2764: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.4111364, 4.2748016), 4326) where cliente_id = 2764;
-- 2765: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0843237, 4.6043975), 4326) where cliente_id = 2765;
-- 2766: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.4643753, 4.760231999999999), 4326) where cliente_id = 2766;
-- 2767: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3500298, 4.8153652), 4326) where cliente_id = 2767;
-- 2769: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10131, 4.7427887), 4326) where cliente_id = 2769;
-- 2770: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2101737, 4.5723496), 4326) where cliente_id = 2770;
-- 2771: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.0469927, 5.8265699), 4326) where cliente_id = 2771;
-- 2772: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.371146, 5.509263), 4326) where cliente_id = 2772;
-- 2773: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12697899999999, 4.706758), 4326) where cliente_id = 2773;
-- 2774: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0530012, 4.8676037), 4326) where cliente_id = 2774;
-- 2775: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.9376309, 5.712592799999999), 4326) where cliente_id = 2775;
-- 2776: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.17895519999999, 4.5789782), 4326) where cliente_id = 2776;
-- 2777: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.063903, 4.654296), 4326) where cliente_id = 2777;
-- 2778: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3639954, 4.3400608), 4326) where cliente_id = 2778;
-- 2779: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.8176884, 5.3103951), 4326) where cliente_id = 2779;
-- 2780: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13365759999999, 4.5851519), 4326) where cliente_id = 2780;
-- 2782: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0841825, 4.6059508), 4326) where cliente_id = 2782;
-- 2783: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0583892, 4.8516802), 4326) where cliente_id = 2783;
-- 2785: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.063474, 4.860815), 4326) where cliente_id = 2785;
-- 2786: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3675876, 4.3331403), 4326) where cliente_id = 2786;
-- 2789: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.06959599999999, 4.723695999999999), 4326) where cliente_id = 2789;
-- 2790: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.466545, 4.760850599999999), 4326) where cliente_id = 2790;
-- 2791: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0911533, 4.687804499999999), 4326) where cliente_id = 2791;
-- 2792: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1145227, 4.5097574), 4326) where cliente_id = 2792;
-- 2793: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2791869, 4.733347999999999), 4326) where cliente_id = 2793;
-- 2794: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1023301, 4.8094731), 4326) where cliente_id = 2794;
-- 2795: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1115159, 4.7472067), 4326) where cliente_id = 2795;
-- 2797: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.050702, 4.862671199999999), 4326) where cliente_id = 2797;
-- 2799: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10457559999999, 4.7441786), 4326) where cliente_id = 2799;
-- 2800: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.210077, 4.7139389), 4326) where cliente_id = 2800;
-- 2801: GEOMETRIC_CENTER — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0682926, 4.8673603), 4326) where cliente_id = 2801;
-- 2803: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.80963779999999, 5.3094942), 4326) where cliente_id = 2803;
-- 2804: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3641854, 4.3399544), 4326) where cliente_id = 2804;
-- 2805: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2777894, 4.7356124), 4326) where cliente_id = 2805;
-- 2806: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.343976, 5.551057), 4326) where cliente_id = 2806;
-- 2807: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0714325, 4.6600936), 4326) where cliente_id = 2807;
-- 2808: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1043243, 4.6942422), 4326) where cliente_id = 2808;
-- 2809: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.05246249999999, 4.8741846), 4326) where cliente_id = 2809;
-- 2810: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0662689, 4.6481831), 4326) where cliente_id = 2810;
-- 2812: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.21437399999999, 4.7151949), 4326) where cliente_id = 2812;
-- 2813: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.465125, 4.76018), 4326) where cliente_id = 2813;
-- 2814: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.22016959999999, 4.7133535), 4326) where cliente_id = 2814;
-- 2815: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0528471, 4.7162994), 4326) where cliente_id = 2815;
-- 2816: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0845789, 4.6042423), 4326) where cliente_id = 2816;
-- 2817: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.9995813, 5.0282968), 4326) where cliente_id = 2817;
-- 2818: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09378670000001, 4.7198607), 4326) where cliente_id = 2818;
-- 2820: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.990805, 5.0119576), 4326) where cliente_id = 2820;
-- 2821: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.027079, 4.732653), 4326) where cliente_id = 2821;
-- 2822: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2653325, 4.852471800000001), 4326) where cliente_id = 2822;
-- 2823: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0249418, 4.9183056), 4326) where cliente_id = 2823;
-- 2824: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07913599999999, 4.679568), 4326) where cliente_id = 2824;
-- 2825: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.0416188, 5.8321329), 4326) where cliente_id = 2825;
-- 2827: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0756785, 4.6528391), 4326) where cliente_id = 2827;
-- 2828: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.81687629999999, 5.3129045), 4326) where cliente_id = 2828;
-- 2829: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0585979, 4.8637568), 4326) where cliente_id = 2829;
-- 2830: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1030698, 4.7036869), 4326) where cliente_id = 2830;
-- 2831: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.115194, 4.6171369), 4326) where cliente_id = 2831;
-- 2832: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0199179, 4.918201499999999), 4326) where cliente_id = 2832;
-- 2833: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12679709999999, 4.6971261), 4326) where cliente_id = 2833;
-- 2835: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2232935, 4.7156487), 4326) where cliente_id = 2835;
-- 2836: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.9390518, 5.7076262), 4326) where cliente_id = 2836;
-- 2837: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.9384197, 5.711314199999999), 4326) where cliente_id = 2837;
-- 2838: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.34720089999999, 5.5440178), 4326) where cliente_id = 2838;
-- 2839: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2256527, 4.7196228), 4326) where cliente_id = 2839;
-- 2841: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13344529999999, 4.7207304), 4326) where cliente_id = 2841;
-- 2842: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14677309999999, 4.6242161), 4326) where cliente_id = 2842;
-- 2843: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1292732, 4.6332074), 4326) where cliente_id = 2843;
-- 2845: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.8091309, 5.3097628), 4326) where cliente_id = 2845;
-- 2846: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.06992149999999, 4.6564496), 4326) where cliente_id = 2846;
-- 2847: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.06621179999999, 4.6811376), 4326) where cliente_id = 2847;
-- 2848: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.054568, 4.856134), 4326) where cliente_id = 2848;
-- 2849: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.26147120000002, 4.8542802), 4326) where cliente_id = 2849;
-- 2850: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1331264, 4.5998372), 4326) where cliente_id = 2850;
-- 2851: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.11562649999999, 5.777450399999999), 4326) where cliente_id = 2851;
-- 2852: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2275321, 4.7150856), 4326) where cliente_id = 2852;
-- 2853: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.81848500000001, 5.308219999999999), 4326) where cliente_id = 2853;
-- 2854: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09868490000001, 4.688695300000001), 4326) where cliente_id = 2854;
-- 2856: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.986284, 5.0244989), 4326) where cliente_id = 2856;
-- 2857: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.00414479999999, 5.027062900000001), 4326) where cliente_id = 2857;
-- 2859: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.05316599999999, 4.716435), 4326) where cliente_id = 2859;
-- 2860: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.103094, 4.7413777), 4326) where cliente_id = 2860;
-- 2861: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11900949999999, 4.5088808), 4326) where cliente_id = 2861;
-- 2862: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2688443, 4.8517801), 4326) where cliente_id = 2862;
-- 2863: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.8179049, 5.305122), 4326) where cliente_id = 2863;
-- 2864: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3515839, 4.8132787), 4326) where cliente_id = 2864;
-- 2865: GEOMETRIC_CENTER — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-72.921576, 5.6973434), 4326) where cliente_id = 2865;
-- 2866: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0454918, 4.8624598), 4326) where cliente_id = 2866;
-- 2867: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.35793570000001, 4.8113749), 4326) where cliente_id = 2867;
-- 2868: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08707509999999, 4.7309301), 4326) where cliente_id = 2868;
-- 2869: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0950565, 4.7061797), 4326) where cliente_id = 2869;
-- 2871: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.127817, 4.7001441), 4326) where cliente_id = 2871;
-- 2872: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.104665, 4.694586), 4326) where cliente_id = 2872;
-- 2873: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.06079369999999, 4.865171000000001), 4326) where cliente_id = 2873;
-- 2874: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.099941, 4.7580859), 4326) where cliente_id = 2874;
-- 2876: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.100781, 4.7016539), 4326) where cliente_id = 2876;
-- 2877: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0996911, 4.672083199999999), 4326) where cliente_id = 2877;
-- 2878: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1479102, 4.671835499999999), 4326) where cliente_id = 2878;
-- 2879: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.000962, 5.036885), 4326) where cliente_id = 2879;
-- 2880: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.224722, 4.590107), 4326) where cliente_id = 2880;
-- 2881: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.35670619999999, 4.811363699999999), 4326) where cliente_id = 2881;
-- 2882: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1146827, 4.715616499999999), 4326) where cliente_id = 2882;
-- 2883: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1401364, 4.6114193), 4326) where cliente_id = 2883;
-- 2884: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0633881, 4.7451012), 4326) where cliente_id = 2884;
-- 2885: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.05208859999999, 4.7564324), 4326) where cliente_id = 2885;
-- 2887: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0925355, 4.7502023), 4326) where cliente_id = 2887;
-- 2888: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.037415, 5.832834), 4326) where cliente_id = 2888;
-- 2889: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.81642529999999, 5.309822), 4326) where cliente_id = 2889;
-- 2891: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.80924449999999, 5.3120689), 4326) where cliente_id = 2891;
-- 2894: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.352124, 4.811103), 4326) where cliente_id = 2894;
-- 2895: ROOFTOP — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.102356, 4.750859), 4326) where cliente_id = 2895;
-- 2896: RANGE_INTERPOLATED — se movio 0.0 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10274869999999, 4.5842119), 4326) where cliente_id = 2896;
