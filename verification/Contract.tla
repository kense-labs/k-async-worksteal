---- MODULE Contract ----
\* sync: 194c0ac8d7657ff393e122548d53880dba8a2dff
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@194c0ac
\* anchor accepted: verification/model.k:5@194c0ac
\* anchor post: verification/model.k:5@194c0ac
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20}
Observed == {5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@194c0ac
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
