function compact = compactTrialResult(result)
%COMPACTTRIALRESULT Remove per-Trial geometry before storing Pilot records.

fields = {'Seed','Nc','MediumCount','PieceCount','TotalPossiblePairs', ...
    'AABBCandidates','AxisCandidates','GJKCalls','TrueEdges', ...
    'LeftContacts','RightContacts','TimeGenerate','TimeWrap','TimeSAP', ...
    'TimeAxis','TimeGJK','TimeElectrode','TimeDSU','TotalTime'};
for index = 1:numel(fields)
    compact.(fields{index}) = result.(fields{index});
end
end
