function value = paperTextV3(key)
%PAPERTEXTV3 Encoding-safe Chinese paper labels from Unicode code points.

switch key
    case 'q2_title'
        value = char([19981 21516 20171 36136 65 20307 31215 20998 25968 ...
            19979 30340 24494 26500 20307 23548 36890 27010 29575]);
    case 'phi_x'
        value = char([20171 36136 65 23454 38469 20307 31215 20998 25968 ...
            32 47 32 37]);
    case 'prob_y'
        value = char([23548 36890 27010 29575]);
    case 'conv_title'
        value = char([20307 31215 20998 25968 48 46 55 48 37 26102 ...
            77 111 110 116 101 32 67 97 114 108 111 23548 36890 ...
            27010 29575 30340 25910 25947 24615]);
    case 'simulation_x'
        value = char([27169 25311 27425 25968 32 77]);
    case 'cumulative'
        value = char([32047 35745 20272 35745]);
    case 'final_probability'
        value = char([53 48 48 48 27425 26368 32456 27010 29575]);
    case 'q3_title'
        value = char([23548 36890 27010 29575 19982 20171 36136 65 ...
            22635 20805 37327 30340 20851 31995]);
    case 'empirical_cdf'
        value = char([32463 39564 20998 24067 20989 25968]);
    case 'probability_090'
        value = char([23548 36890 27010 29575 48 46 57 48]);
    case 'critical_phi'
        value = char([20020 30028 22635 20805 29575]);
    case 'bootstrap_ci'
        value = char([66 111 111 116 115 116 114 97 112 32 57 53 37 ...
            32622 20449 21306 38388]);
    otherwise
        error('paperTextV3:UnknownKey', 'Unknown paper text key: %s', key);
end
end
