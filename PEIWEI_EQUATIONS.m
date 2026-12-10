%Parameters

%This is the length of each step of the simulation in seconds
StepLength= 60;
%This is how many steps one full run through of the simulation takes
BattleLength= 18000;
%red is UK
%blue is france
%these numbers are for first half of the battle
CBI= 14000;
IBI= 48000;
ABI= 250;
CRI=6475;
IRI=16000;
ARI=160;
distCC_init=2000;
distCI_init=1600;
distCA_init=1500;
distIC_init=1700;
distII_init=1500;
distIA_init=1500;
distAC_init=1300;
distAI_init=1000;
distAA_init=700;
%Speed in battle in meters per second
CBSpeed=1.36111;
IBSpeed=0.852593333;
ABSpeed=0.852593333/3
%Atk range in meters, this is where units transition from close range to
%long range attack.
CBAtkRange=
IBAtkRange=
ABAtkRange=365.76;
%This is attack of a certain unit against the enemy unit of that type. for
%example, cavalry might be better against artillery than other infantry.
CBAtkC=
CBAtkI=
CBAtkA=
IBAtkC=
IBAtkI=
IBAtkA=
ABAtkC=
ABAtkI=
ABAtkA=
%ranged attack effectiveness equations, these are annonymous functions that
%take in distance
IBAtkEqu= @(dist)
ABAtkEqu= 900;
%The melee attack effectiveness of the infantry and artillery
IBMAtk=
ABMAtkEqu=
CBTarEqu=
IBTarEqu=
ABTarEqu=

%
%Red
%

CRSpeed=1.36111;
IRSpeed=0.9525;
ARSpeed= 0.9525/2;
CRAtkRange=
IRAtkRange=
ARAtkRange=365.76;
CRAtkC=
CRAtkI=
CRAtkA=
IRAtkC=
IRAtkI=
IRAtkA=
ARAtkC=
ARAtkI=
ARAtkA=
IRAtkEqu=
ARAtkEqu=800;
%The melee attack effectiveness of the infantry and artillery
IBMAtk=
ABMAtkEqu=
CRTarEqu=
IRTarEqu=
ARTarEqu=


[CBT,IBT,ABT,CRT,IRT,ART] = simBattle(StepLength,BattleLength, ...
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
    CBTarEqu,IBTarEqu,ABTarEqu,...
    CRSpeed,IRSpeed,ARSpeed,...
    CRAtkRange,IRAtkRange,ARAtkRange, ...
    CRAtkC,CRAtkI,CRAtkA, ...
    IRAtkC,IRAtkI,IRAtkA, ...
    ARAtkC,ARAtkI,ARAtkA, ...
    IRAtkEqu,ARAtkEqu, ...
    CRTarEqu,IRTarEqu,ARTarEqu);

%Plot troop counts



%
%
%
%
%Function
%
%
%
%

function [CBT,IBT,ABT,CRT,IRT,ART,simEnd] = simBattle(StepLength,BattleLength, ...
    CBI,IBI,ABI,CRI,IRI,ARI, ...
    distCC_init,distCI_init,distCA_init, ...
    distIC_init,distII_init,distIA_init, ...
    distAC_init,distAI_init,distAA_init, ...
    CBSpeed,IBSpeed,ABSpeed,...
    CBAtkRange,IBAtkRange,ABAtkRange, ...
    CBAtkC,CBAtkI,CBAtkA, ...
    IBAtkC,IBAtkI,IBAtkA, ...
    ABAtkC,ABAtkI,ABAtkA, ...
    IBAtkEqu,ABAtkEqu, ...
    IBMAtk,ABMAtkEqu,...
    CBTarEqu,IBTarEqu,ABTarEqu,...
    CRSpeed,IRSpeed,ARSpeed,...
    CRAtkRange,IRAtkRange,ARAtkRange, ...
    CRAtkC,CRAtkI,CRAtkA, ...
    IRAtkC,IRAtkI,IRAtkA, ...
    ARAtkC,ARAtkI,ARAtkA, ...
    IRAtkEqu,ARAtkEqu, ...
    IRMAtk,ARMAtkEqu,...
    CRTarEqu,IRTarEqu,ARTarEqu)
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
    %CBTarEqu is an annonymous function that outputs either "C", "I", or "A" when
    %provdied with Cavalry troops, Infantry troops, Artillery troops, Distance to C, Distance to I, Distance to A. effectively
    %it dictates which enemy unit is being targeted and attacked. Only one
    %can be targeted at a time and if the output is anything other than C,I
    %or A, It will throw an error. They calculate target at the start of
    %every step before they attack
    %M capitalized in the name like ABMAtkEqu, means its the melee or close
    %range number for that unit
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

    %Target Definitions
    tarCB = "C";
    tarIB = "C";
    tarAB = "C";
    tarCR = "C";
    tarIR = "C";
    tarAR = "C";
    

    %The change (Derivative with respect to Time) in a unit (Cavalry,
    %Infantry, Artillery) for the color (Blue, Red)
    %Should only ever be negative
    DTCB=0;
    DTIB=0;
    DTAB=0;
    DTCR=0;
    DTIR=0;
    DTAR=0;

    %Winner Display
    teamWon="None";

    %Demots the simestep of the end of the simulation
    simEnd = 2;

    %
    %
    % MAIN BATTLE LOOP
    %
    %



    for t = 2:BattleLength
        %increment simEnd
        simEnd=t;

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

        %Targeting Calculations

        tarCB = CBTarEqu(CRT(t-1),IRT(t-1),ART(t-1),distCC,distCI,distCA);
        tarIB = IBTarEqu(CRT(t-1),IRT(t-1),ART(t-1),distIC,distII,distIA);
        tarAB = ABTarEqu(CRT(t-1),IRT(t-1),ART(t-1),distAC,distAI,distAA);
        tarCR = CRTarEqu(CBT(t-1),IBT(t-1),ABT(t-1),distCC,distIC,distAC);
        tarIR = IRTarEqu(CBT(t-1),IBT(t-1),ABT(t-1),distCI,distII,distAI);
        tarAR = ARTarEqu(CBT(t-1),IBT(t-1),ABT(t-1),distCA,distIA,distAA);

        targets = [tarCB, tarIB, tarAB, tarCR, tarIR, tarAR];
        if any(~ismember(targets, ["C", "I", "A"]))
            error('Targeting equations must return "C", "I", or "A".');
        end

        %Calculations for the change in units for this time step
        %Uses the order of Blue, Red then Cavalry, Infantry, Artillery.
        %Calculations for the change in Blue Calavry

        %
        %Blue Troops
        %

        %Blue Cavalry

        %Blue Cavalry losses by Red Cavalry
        if (distCC <= CRAtkRange && tarCR == "C")
            %melee
            DTCB = DTCB - CRAtkC*cavRed*StepLength;
        elseif (tarCR ~= "C")
            %Not Targeted
            DTCB = DTCB - 0;
        else
            %Ranged
            DTCB = DTCB - 0;
        end
        %Blue Cavalry losses by Red Infantry
        if (distCI<= IRAtkRange && tarIR == "C")
            %Melee
            DTCB = DTCB - IRAtkC*infRed*IRMAtk*StepLength;
        elseif (tarIR ~= "C")
            %Not Targeted
            DTCB = DTCB - 0;
        else
            %Ranged
            DTCB = DTCB - IRAtkC*infRed*IRAtkEqu(distCI)*StepLength;
        end
        %Blue Cavalry losses by Red Artillery
        if (distCA<= ARAtkRange && tarAR == "C")
            %close range
            DTCB = DTCB - ARAtkC*artRed*ARMAtkEqu(distCA)*StepLength;
        elseif (tarAR ~= "C")
            %Not Targeted
            DTCB = DTCB - 0;
        else
            %Ranged
            DTCB = DTCB - ARAtkC*artRed*ARAtkEqu(distCA)*StepLength;
        end

        %Blue Infantry

        %Blue Infantry losses by Red Cavalry
        if (distIC <= CRAtkRange && tarCR == "I")
            %melee
            DTIB = DTIB - CRAtkI*cavRed*StepLength;
        elseif (tarCR ~= "I")
            %Not Targeted
            DTIB = DTIB - 0;
        else
            %Ranged
            DTIB = DTIB - 0;
        end
        %Blue Infantry losses by Red Infantry
        if (distII<= IRAtkRange && tarIR == "I")
            %Melee
            DTIB = DTIB - IRAtkI*infRed*IRMAtk*StepLength;
        elseif (tarIR ~= "I")
            %Not Targeted
            DTIB = DTIB - 0;
        else
            %Ranged
            DTIB = DTIB - IRAtkI*infRed*IRAtkEqu(distII)*StepLength;
        end
        %Blue Infantry losses by Red Artillery
        if (distIA<= ARAtkRange && tarAR == "I")
            %close range
            DTIB = DTIB - ARAtkI*artRed*ARMAtkEqu(distIA)*StepLength;
        elseif (tarAR ~= "I")
            %Not Targeted
            DTIB = DTIB - 0;
        else
            %Ranged
            DTIB = DTIB - ARAtkI*artRed*ARAtkEqu(distIA)*StepLength;
        end

        %Blue Artillery

        %Blue Artillery losses by Red Cavalry
        if (distAC <= CRAtkRange && tarCR == "A")
            %melee
            DTAB = DTAB - CRAtkA*cavRed*StepLength;
        elseif (tarCR ~= "A")
            %Not Targeted
            DTAB = DTAB - 0;
        else
            %Ranged
            DTAB = DTAB - 0;
        end
        %Blue Artillery losses by Red Infantry
        if (distAI<= IRAtkRange && tarIR == "A")
            %Melee
            DTAB = DTAB - IRAtkA*infRed*IRMAtk*StepLength;
        elseif (tarIR ~= "A")
            %Not Targeted
            DTAB = DTAB - 0;
        else
            %Ranged
            DTAB = DTAB - IRAtkA*infRed*IRAtkEqu(distAI)*StepLength;
        end
        %Blue Artillery losses by Red Artillery
        if (distAA<= ARAtkRange && tarAR == "A")
            %close range
            DTAB = DTAB - ARAtkA*artRed*ARMAtkEqu(distAA)*StepLength;
        elseif (tarAR ~= "A")
            %Not Targeted
            DTAB = DTAB - 0;
        else
            %Ranged
            DTAB = DTAB - ARAtkA*artRed*ARAtkEqu(distAA)*StepLength;
        end 

        %
        %Red Troops
        %

        %Red Cavalry

        %Red Cavalry losses by Blue Cavalry
        if (distCC <= CBAtkRange && tarCB == "C")
            %melee
            DTCR = DTCR - CBAtkC*cavBlue*StepLength;
        elseif (tarCB ~= "C")
            %Not Targeted
            DTCR = DTCR - 0;
        else
            %Ranged
            DTCR = DTCR - 0;
        end
        %Red Cavalry losses by Blue Infantry
        if (distIC<= IBAtkRange && tarIB == "C")
            %Melee
            DTCR = DTCR - IBAtkC*infBlue*IBMAtk*StepLength;
        elseif (tarIB ~= "C")
            %Not Targeted
            DTCR = DTCR - 0;
        else
            %Ranged
            DTCR = DTCR - IBAtkC*infBlue*IBAtkEqu(distIC)*StepLength;
        end
        %Red Cavalry losses by Blue Artillery
        if (distAC<= ABAtkRange && tarAB == "C")
            %close range
            DTCR = DTCR - ABAtkC*artBlue*ABMAtkEqu(distAC)*StepLength;
        elseif (tarAB ~= "C")
            %Not Targeted
            DTCR = DTCR - 0;
        else
            %Ranged
            DTCR = DTCR - ABAtkC*artBlue*ABAtkEqu(distAC)*StepLength;
        end

        %Red Infantry

        %Red Infantry losses by Blue Cavalry
        if (distCI <= CBAtkRange && tarCB == "I")
            %melee
            DTIR = DTIR - CBAtkI*cavBlue*StepLength;
        elseif (tarCB ~= "I")
            %Not Targeted
            DTIR = DTIR - 0;
        else
            %Ranged
            DTIR = DTIR - 0;
        end
        %Red Infantry losses by Blue Infantry
        if (distII<= IBAtkRange && tarIB == "I")
            %Melee
            DTIR = DTIR - IBAtkI*infBlue*IBMAtk*StepLength;
        elseif (tarIB ~= "I")
            %Not Targeted
            DTIR = DTIR - 0;
        else
            %Ranged
            DTIR = DTIR - IBAtkI*infBlue*IBAtkEqu(distII)*StepLength;
        end
        %Red Infantry losses by Blue Artillery
        if (distAI<= ABAtkRange && tarAB == "I")
            %close range
            DTIR = DTIR - ABAtkI*artBlue*ABMAtkEqu(distAI)*StepLength;
        elseif (tarAB ~= "I")
            %Not Targeted
            DTIR = DTIR - 0;
        else
            %Ranged
            DTIR = DTIR - ABAtkI*artBlue*ABAtkEqu(distAI)*StepLength;
        end

        %Red Artillery

        %Red Artillery losses by Blue Cavalry
        if (distCA <= CBAtkRange && tarCB == "A")
            %melee
            DTAR = DTAR - CBAtkA*cavBlue*StepLength;
        elseif (tarCB ~= "A")
            %Not Targeted
            DTAR = DTAR - 0;
        else
            %Ranged
            DTAR = DTAR - 0;
        end
        %Red Artillery losses by Blue Infantry
        if (distIA<= IBAtkRange && tarIB == "A")
            %Melee
            DTAR = DTAR - IBAtkA*infBlue*IBMAtk*StepLength;
        elseif (tarIB ~= "A")
            %Not Targeted
            DTAR = DTAR - 0;
        else
            %Ranged
            DTAR = DTAR - IBAtkA*infBlue*IBAtkEqu(distIA)*StepLength;
        end
        %Red Artillery losses by Blue Artillery
        if (distAA<= ABAtkRange && tarAB == "A")
            %close range
            DTAR = DTAR - ABAtkA*artBlue*ABMAtkEqu(distAA)*StepLength;
        elseif (tarAB ~= "A")
            %Not Targeted
            DTAR = DTAR - 0;
        else
            %Ranged
            DTAR = DTAR - ABAtkA*artBlue*ABAtkEqu(distAA)*StepLength;
        end    




        %Assignments for the final numbers this time stamp
        CBT(t) = max(0,CBT(t-1) + DTCB);
        IBT(t) = max(0,IBT(t-1) + DTIB);
        ABT(t) = max(0,ABT(t-1) + DTAB);
        CRT(t) = max(0,CRT(t-1) + DTCR);
        IRT(t) = max(0,IRT(t-1) + DTIR);
        ART(t) = max(0,ART(t-1) + DTAR);

        if (CBT+IBT+ABT <= 0)
            teamWon="Red";
            break
        elseif (CRT+IRT+ART <=0)
            teamWon="Blue";
            break
        end
         

        %Change distance
        distCC = max(0,distCC - CBSpeed*StepLength - CRSpeed*StepLength);
        distCI = max(0,distCI - CBSpeed*StepLength - IRSpeed*StepLength);
        distCA = max(0,distCA - CBSpeed*StepLength - ARSpeed*StepLength);
        distIC = max(0,distIC - IBSpeed*StepLength - CRSpeed*StepLength);
        distII = max(0,distII - IBSpeed*StepLength - IRSpeed*StepLength);
        distIA = max(0,distIA - IBSpeed*StepLength - ARSpeed*StepLength);
        distAC = max(0,distAC - ABSpeed*StepLength - CRSpeed*StepLength);
        distAI = max(0,distAI - ABSpeed*StepLength - IRSpeed*StepLength);
        distAA = max(0,distAA - ABSpeed*StepLength - ARSpeed*StepLength);
    end
%Victory display
if teamWon == "Red" | "Blue"
    disp("The " + teamWon + " Won");
end
end