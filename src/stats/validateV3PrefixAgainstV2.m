function validateV3PrefixAgainstV2(v3State, v2State)
%VALIDATEV3PREFIXAGAINSTV2 Require lossless preservation of Trials 1..3000.

prefixCount = 3000;
requiredFields = {'TrialIndex','Seed','Nc','PieceCount','TotalPairs', ...
    'AABBCandidates','AxisCandidates','GJKCalls','TrueEdges', ...
    'TimeGenerate','TimeWrap','TimeSAP','TimeAxis','TimeGJK','TimeDSU', ...
    'TotalTime','ErrorCode','ErrorMessage','RetryCount','CompletedFlag'};
for index = 1:numel(requiredFields)
    name = requiredFields{index};
    v3Value = v3State.(name)(1:prefixCount, :);
    v2Value = v2State.(name)(1:prefixCount, :);
    if ~isequaln(v3Value, v2Value)
        error('validateV3PrefixAgainstV2:FieldMismatch', ...
            'V3 prefix differs from frozen V2 field %s.', name);
    end
end
end
