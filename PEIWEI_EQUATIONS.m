





function [CBT,IBT,ABT,CRT,IRT,ART] = simBattle(StepLength,BattleLength, ...
    CBI,IBI,ABI,CRI,IRI,ARI, ...
    DistCC_init,DistCI_init,DistCA_init, ...
    DistIC_init,DistII_init,DistIA_init, ...
    DistAC_init,DistAI_init,DistAA_init, ...
    CBSpeed,IBSpeed,ABSpeed,...
    CBAtkRange,IBAtkRange,ABtkRange, ...
    CBAtkC,CBAtkI,CBAtkA, ...
    IBAtkC,IBAtkI,IBAtkA, ...
    ABAtkC,ABAtkI,ABAtkA, ...
    IBAtkEqu,ABAtkEqu,...
    CRSpeed,IRSpeed,ARSpeed,...
    CRAtkRange,IRAtkRange,ARtkRange, ...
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
    %DistCC_init stands for the initial distance between the Blue Cavalry
    %and the Red Cavalry in meters
    %CBSpeed is the speed that the cavalry moves across the field toward
    %the other side (also known as how fast its distance shrinks) in mps
    %CBAtkRange is the distance from the unit where it changes from its
    %long range attack to its short range one.
    %CBAtkC means the Cavalry Blue attack against Cavalry, so how effective
    %blues cavalry is against reds cavalry per second
    %IBAtkEqu is the equation (anonomous function) that defines the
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
        
        cavBlue=CBT(t);
        cavRed=CRT(t);
        infBlue= IBT(t);
        infRed= IRT(t);
        artBlue= ABT(t);
        artRed= ART(t);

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
            DTCB = DTCB - CRAtkC*cavRed;
        else
            %Ranged
            DTCB = DTCB - 0;
        end
        %Blue Cavalry losses by Red Infantry
        if (distCI<= IRAtkRange)
            %Melee
            DTCB = DTCB - IRAtkC*infRed;
        else
            %Ranged
            DTCB = DTCB - IRAtkC*infRed*IRAtkEqu;
        end
        %Blue Cavalry losses by Red Artillery
        if (distCA<= ARAtkRange)
            %close range
            DTCB = DTCB - ARAtkC*artRed;
        else
            %Ranged
            DTCB = DTCB - ARAtkC*artRed*ARAtkEqu;
        end

        %Blue Infantry

        %Blue Infantry losses by Red Cavalry
        if (distIC <= CRAtkRange)
            %melee
            DTIB = DTIB - CRAtkI*cavRed;
        else
            %Ranged
            DTIB = DTIB - 0;
        end
        %Blue Infantry losses by Red Infantry
        if (distII<= IRAtkRange)
            %Melee
            DTIB = DTIB - IRAtkI*infRed;
        else
            %Ranged
            DTIB = DTIB - IRAtkI*infRed*IRAtkEqu;
        end
        %Blue Infantry losses by Red Artillery
        if (distIA<= ARAtkRange)
            %close range
            DTIB = DTIB - ARAtkI*artRed;
        else
            %Ranged
            DTIB = DTIB - ARAtkI*artRed*ARAtkEqu;
        end

        %Blue Artillery

        %Blue Artillery losses by Red Cavalry
        if (distAC <= CRAtkRange)
            %melee
            DTAB = DTAB - CRAtkA*cavRed;
        else
            %Ranged
            DTAB = DTAB - 0;
        end
        %Blue Artillery losses by Red Infantry
        if (distAI<= IRAtkRange)
            %Melee
            DTAB = DTAB - IRAtkA*infRed;
        else
            %Ranged
            DTAB = DTAB - IRAtkA*infRed*IRAtkEqu;
        end
        %Blue Artillery losses by Red Artillery
        if (distAA<= ARAtkRange)
            %close range
            DTAB = DTAB - ARAtkA*artRed;
        else
            %Ranged
            DTAB = DTAB - ARAtkA*artRed*ARAtkEqu;
        end    



        %Assignments for the final numbers this time stamp
        CBT(t) = CBT(t-1) + DTCB;
        IBT(t) = IBT(t-1) + DTIB;
        ABT(t) = ABT(t-1) + DTAB;


        %Change distance
    end

end