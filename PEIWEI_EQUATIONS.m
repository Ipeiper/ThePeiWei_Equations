





function [CBT,IBT,ABT,CRT,IRT,ART] = simBattle(StepLength,BattleLength, ...
    CBI,IBI,ABI,CRI,IRI,ARI, ...
    distCC_init,distCI_init,distCA_init, ...
    distIC_init,distII_init,distIA_init, ...
    distAC_init,distAI_init,distAA_init, ...
    CBSpeed,IBSpeed,ABSpeed,...
    CBAtkRange,IBAtkRange,ABAtkRange, ...
    CBAtkC,CBAtkI,CBAtkA, ...
    IBAtkC,IBAtkI,IBAtkA, ...
    ABAtkC,ABAtkI,ABAtkA, ...
    IBAtkEqu,ABAtkEqu,...
    CRSpeed,IRSpeed,ARSpeed,...
    CRAtkRange,IRAtkRange,ARAtkRange, ...
    CRAtkC,CRAtkI,CRAtkA, ...
    IRAtkC,IRAtkI,IRAtkA, ...
    ARAtkC,ARAtkI,ARAtkA, ...
    IRAtkEqu,ARAtkEqu)
%Simulates a battle using the provided information
    %StepLength defines how long, in seconds, each step is
    %BattleLength is how long the battle will last in steps
    %
    %
    %CBT stands for Cavalry Blue over Time, and so on and so fourth.
    %These should be (BattleLength) long vectors containing the number of
    %the specificed unit at each time step
    %CBI stands for Cavalry Blue Initial, etc
    %distCC_init stands for the initial distance between the Blue Cavalry
    %and the Red Cavalry in meters
    %CBSpeed is the speed that the cavalry moves across the field toward
    %the other side (also known as how fast its distance shrinks) in mps
    %CBAtkRange is the distance from the unit where it changes from its
    %long range attack to its short range one.
    %CBAtkC means the Cavalry Blue attack against Cavalry, so how effective
    %blues cavalry is against reds cavalry per second
    %IBAtkEqu is the equation (anonymous function) that defines the
    %effectiveness (from 0-1) of the attack per second, as a funciton of distance in
    %meters
    %
    %
    %
    %
    %
    %
    
    %The amount of Cavalry Blue at a specific timestamp
    CBT=zeros(BattleLength,1);
    IBT=zeros(BattleLength,1);
    ABT=zeros(BattleLength,1);
    CRT=zeros(BattleLength,1);
    IRT=zeros(BattleLength,1);
    ART=zeros(BattleLength,1);
    

    %Initial Assignments for units over time
    CBT(1)=CBI;
    IBT(1)=IBI;
    ABT(1)=ABI;
    CRT(1)=CRI;
    IRT(1)=IRI;
    ART(1)=ARI;

    %Initial distance Assignments
    distCC = distCC_init;
    distCI = distCI_init;
    distCA = distCA_init;
    distIC = distIC_init;
    distII = distII_init;
    distIA = distIA_init;
    distAC = distAC_init;
    distAI = distAI_init;
    distAA = distAA_init;
    

    %The change (Derivative with respect to Time) in a unit (Cavalry,
    %Infantry, Artillery) for the color (Blue, Red)
    %Should only ever be negative
    DTCB=0;
    DTIB=0;
    DTAB=0;
    DTCR=0;
    DTIR=0;
    DTAR=0;

    for t = 2:BattleLength
        %Reset Variables for next time step
        DTCB=0;
        DTIB=0;
        DTAB=0;
        DTCR=0;
        DTIR=0;
        DTAR=0;
        
        cavBlue=CBT(t-1);
        cavRed=CRT(t-1);
        infBlue= IBT(t-1);
        infRed= IRT(t-1);
        artBlue= ABT(t-1);
        artRed= ART(t-1);

        %Calculations for the change in units for this time step
        %Uses the order of Blue, Red then Cavalry, Infantry, Artillery.
        %Calculations for the change in Blue Calavry

        %
        %Blue Troops
        %

        %Blue Cavalry

        %Blue Cavalry losses by Red Cavalry
        if (distCC <= CRAtkRange)
            %melee
            DTCB = DTCB - CRAtkC*cavRed*StepLength;
        else
            %Ranged
            DTCB = DTCB - 0;
        end
        %Blue Cavalry losses by Red Infantry
        if (distCI<= IRAtkRange)
            %Melee
            DTCB = DTCB - IRAtkC*infRed*StepLength;
        else
            %Ranged
            DTCB = DTCB - IRAtkC*infRed*IRAtkEqu(distCI)*StepLength;
        end
        %Blue Cavalry losses by Red Artillery
        if (distCA<= ARAtkRange)
            %close range
            DTCB = DTCB - ARAtkC*artRed*StepLength;
        else
            %Ranged
            DTCB = DTCB - ARAtkC*artRed*ARAtkEqu(distCA)*StepLength;
        end

        %Blue Infantry

        %Blue Infantry losses by Red Cavalry
        if (distIC <= CRAtkRange)
            %melee
            DTIB = DTIB - CRAtkI*cavRed*StepLength;
        else
            %Ranged
            DTIB = DTIB - 0;
        end
        %Blue Infantry losses by Red Infantry
        if (distII<= IRAtkRange)
            %Melee
            DTIB = DTIB - IRAtkI*infRed*StepLength;
        else
            %Ranged
            DTIB = DTIB - IRAtkI*infRed*IRAtkEqu(distII)*StepLength;
        end
        %Blue Infantry losses by Red Artillery
        if (distIA<= ARAtkRange)
            %close range
            DTIB = DTIB - ARAtkI*artRed*StepLength;
        else
            %Ranged
            DTIB = DTIB - ARAtkI*artRed*ARAtkEqu(distIA)*StepLength;
        end

        %Blue Artillery

        %Blue Artillery losses by Red Cavalry
        if (distAC <= CRAtkRange)
            %melee
            DTAB = DTAB - CRAtkA*cavRed*StepLength;
        else
            %Ranged
            DTAB = DTAB - 0;
        end
        %Blue Artillery losses by Red Infantry
        if (distAI<= IRAtkRange)
            %Melee
            DTAB = DTAB - IRAtkA*infRed*StepLength;
        else
            %Ranged
            DTAB = DTAB - IRAtkA*infRed*IRAtkEqu(distAI)*StepLength;
        end
        %Blue Artillery losses by Red Artillery
        if (distAA<= ARAtkRange)
            %close range
            DTAB = DTAB - ARAtkA*artRed*StepLength;
        else
            %Ranged
            DTAB = DTAB - ARAtkA*artRed*ARAtkEqu(distAA)*StepLength;
        end 

        %
        %Red Troops
        %

        %Red Cavalry

        %Red Cavalry losses by Blue Cavalry
        if (distCC <= CBAtkRange)
            %melee
            DTCR = DTCR - CBAtkC*cavBlue*StepLength;
        else
            %Ranged
            DTCR = DTCR - 0;
        end
        %Red Cavalry losses by Blue Infantry
        if (distIC<= IBAtkRange)
            %Melee
            DTCR = DTCR - IBAtkC*infBlue*StepLength;
        else
            %Ranged
            DTCR = DTCR - IBAtkC*infBlue*IBAtkEqu(distIC)*StepLength;
        end
        %Red Cavalry losses by Blue Artillery
        if (distAC<= ABAtkRange)
            %close range
            DTCR = DTCR - ABAtkC*artBlue*StepLength;
        else
            %Ranged
            DTCR = DTCR - ABAtkC*artBlue*ABAtkEqu(distAC)*StepLength;
        end

        %Red Infantry

        %Red Infantry losses by Blue Cavalry
        if (distCI <= CBAtkRange)
            %melee
            DTIR = DTIR - CBAtkI*cavBlue*StepLength;
        else
            %Ranged
            DTIR = DTIR - 0;
        end
        %Red Infantry losses by Blue Infantry
        if (distII<= IBAtkRange)
            %Melee
            DTIR = DTIR - IBAtkI*infBlue*StepLength;
        else
            %Ranged
            DTIR = DTIR - IBAtkI*infBlue*IBAtkEqu(distII)*StepLength;
        end
        %Red Infantry losses by Blue Artillery
        if (distAI<= ABAtkRange)
            %close range
            DTIR = DTIR - ABAtkI*artBlue*StepLength;
        else
            %Ranged
            DTIR = DTIR - ABAtkI*artBlue*ABAtkEqu(distAI)*StepLength;
        end

        %Red Artillery

        %Red Artillery losses by Blue Cavalry
        if (distCA <= CBAtkRange)
            %melee
            DTAR = DTAR - CBAtkA*cavBlue*StepLength;
        else
            %Ranged
            DTAR = DTAR - 0;
        end
        %Red Artillery losses by Blue Infantry
        if (distIA<= IBAtkRange)
            %Melee
            DTAR = DTAR - IBAtkA*infBlue*StepLength;
        else
            %Ranged
            DTAR = DTAR - IBAtkA*infBlue*IBAtkEqu(distIA)*StepLength;
        end
        %Red Artillery losses by Blue Artillery
        if (distAA<= ABAtkRange)
            %close range
            DTAR = DTAR - ABAtkA*artBlue*StepLength;
        else
            %Ranged
            DTAR = DTAR - ABAtkA*artBlue*ABAtkEqu(distAA)*StepLength;
        end    




        %Assignments for the final numbers this time stamp
        CBT(t) = CBT(t-1) + DTCB;
        IBT(t) = IBT(t-1) + DTIB;
        ABT(t) = ABT(t-1) + DTAB;
        CRT(t) = CRT(t-1) + DTCR;
        IRT(t) = IRT(t-1) + DTIR;
        ART(t) = ART(t-1) + DTAR;


        %Change distance
        distCC = distCC - CBSpeed*StepLength - CRSpeed*StepLength;
        distCI = distCI - CBSpeed*StepLength - IRSpeed*StepLength;
        distCA = distCA - CBSpeed*StepLength - ARSpeed*StepLength;
        distIC = distIC - IBSpeed*StepLength - CRSpeed*StepLength;
        distII = distII - IBSpeed*StepLength - IRSpeed*StepLength;
        distIA = distIA - IBSpeed*StepLength - ARSpeed*StepLength;
        distAC = distAC - ABSpeed*StepLength - CRSpeed*StepLength;
        distAI = distAI - ABSpeed*StepLength - IRSpeed*StepLength;
        distAA = distAA - ABSpeed*StepLength - ARSpeed*StepLength;
    end

end