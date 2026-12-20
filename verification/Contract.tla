---- MODULE Contract ----
\* sync: 0bf688a85ccb20d3c80d6031619f1da4a330dfe4
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@0bf688a
\* anchor accepted: verification/model.k:5@0bf688a
\* anchor post: verification/model.k:5@0bf688a
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {2,3,5,6,7,10,11,13,14,15,18,21,22,26,27,29,30,31,34,35,37,38,39,42,45,46,50,51,53,54,55,58,59,61,62,63,66,69,70,74,75,77,78,79,82,83,85,86,87,90,93,94}
Observed == {2,3,5,6,7,10,11,13,14,15,18,21,22,26,27,29,30,31,34,35,37,38,39,42,45,46,50,51,53,54,55,58,59,61,62,63,66,69,70,74,75,77,78,79,82,83,85,86,87,90,93,94}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61,62,63,64,65,66,67,68,69,70,71,72,73,74,75,76,77,78,79,80,81,82,83,84,85,86,87,88,89,90,91,92,93,94,95,96,97,98,99,100,101,102,103,104,105,106,107,108,109,110,111,112,113,114,115,116,117,118,119,120}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@0bf688a
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
