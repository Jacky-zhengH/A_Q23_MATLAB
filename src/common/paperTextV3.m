function value = paperTextV3(key)
%PAPERTEXTV3 Encoding-safe Chinese paper labels from Unicode code points.

switch key
    case 'q2_title'
        value = char([19981 21516 20171 36136 65 20307 31215 20998 25968 ...
            19979 30340 24494 26500 20307 23548 36890 27010 29575]);
    case 'phi_x'
        value = char([20171 36136 65 23454 38469 20307 31215 20998 25968 ...
            32 47 32 37]);
    case 'phi_design_x'
        value = char([20171 36136 65 20307 31215 20998 25968 32 47 32 37]);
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
    case 'probability_percent_y'
        value = char([23548 36890 27010 29575 32 47 32 37]);
    case 'q3_handoff_title'
        value = char([20171 36136 65 22635 20805 29575 19982 24494 26500 ...
            20307 23548 36890 27010 29575 20851 31995 21450 57 48 37 ...
            20020 30028 28857]);
    case 'final_estimate_approx'
        value = char([26368 32456 20272 35745 32422]);
    case 'critical_phi_approx'
        value = char([20020 30028 22635 20805 29575 32422]);
    case 'filter_title'
        value = char([31354 38388 20505 36873 31579 36873 21387 32553 ...
            25928 26524]);
    case 'mean_count_y'
        value = char([24179 22343 25968 37327]);
    case 'pair_theoretical'
        value = char([29702 35770 80 97 105 114]);
    case 'sap_candidates'
        value = char([83 65 80 20505 36873]);
    case 'axis_candidates'
        value = char([36724 36317 20505 36873]);
    case 'gjk_label'
        value = char([71 74 75]);
    case 'true_edges'
        value = char([30495 23454 36793]);
    case 'cumulative_mc'
        value = char([32047 35745 77 111 110 116 101 32 67 97 114 108 ...
            111 20272 35745]);
    case 'final_5000_estimate'
        value = char([53 48 48 48 27425 26368 32456 20272 35745]);
    case 'empirical_probability'
        value = char([32463 39564 23548 36890 27010 29575]);
    case 'target_90_probability'
        value = char([57 48 37 30446 26631 27010 29575]);
    case 'critical_filling'
        value = char([20020 30028 22635 20805 29575]);
    case 'handoff_q2_table_file'
        value = char([81 50 95 19981 21516 20307 31215 20998 25968 ...
            23548 36890 27010 29575 46 99 115 118]);
    case 'handoff_convergence_table_file'
        value = char([81 50 95 48 55 48 22635 20805 29575 95 77 111 ...
            110 116 101 67 97 114 108 111 25910 25947 24615 46 99 115 118]);
    case 'handoff_q3_table_file'
        value = char([81 51 95 57 48 27010 29575 20020 30028 22635 ...
            20805 29575 46 99 115 118]);
    case 'handoff_performance_table_file'
        value = char([81 50 51 95 31354 38388 31579 36873 25928 29575 ...
            46 99 115 118]);
    case 'handoff_figure6_file'
        value = char([22270 54 95 20307 31215 20998 25968 19982 23548 ...
            36890 27010 29575 46 112 110 103]);
    case 'handoff_figure6_wilson_file'
        value = char([22270 54 95 20307 31215 20998 25968 19982 23548 ...
            36890 27010 29575 95 87 105 108 115 111 110 67 73 46 ...
            112 110 103]);
    case 'handoff_figure7_file'
        value = char([22270 55 95 48 55 48 22635 20805 29575 95 77 ...
            111 110 116 101 67 97 114 108 111 25910 25947 24615 46 ...
            112 110 103]);
    case 'handoff_figure8_file'
        value = char([22270 56 95 57 48 27010 29575 20020 30028 22635 ...
            20805 29575 46 112 110 103]);
    case 'handoff_figure9_file'
        value = char([22270 57 95 31354 38388 20505 36873 31579 36873 ...
            21387 32553 25928 26524 46 112 110 103]);
    otherwise
        error('paperTextV3:UnknownKey', 'Unknown paper text key: %s', key);
end
end
