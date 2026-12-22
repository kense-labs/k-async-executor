---- MODULE Contract ----
\* sync: 6ece5b3d72488501a2abf13338033fd0eb39615f
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@6ece5b3
\* anchor accepted: verification/model.k:5@6ece5b3
\* anchor post: verification/model.k:5@6ece5b3
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {3,4,5,6,9,10,11,12,15,16,17,18,21,22,23,24,27,28,29,30,31}
Observed == {3,4,5,6,9,10,11,12,15,16,17,18,21,22,23,24,27,28,29,30,31}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@6ece5b3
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
