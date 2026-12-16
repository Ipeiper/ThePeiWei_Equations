%squareLawCheck.m
%Checks the numerical methods on the simplest case of the Waterloo model:
%Lanchester's square law (one unit type per side, fixed distance, no events),
%which has an exact solution. Compares three ways of solving it:
%   1. the exact solution (cosh/sinh)
%   2. ode45, with an event that stops the battle when one side reaches zero
%   3. the fixed-step Euler method used in waterloo_lanchester.m
%
%Square law:  dR/dt = -b*B   (UK losses come from French fire)
%             dB/dt = -r*R   (French losses come from UK fire)

%% Parameters: UK and French infantry firing at 100 m, same values as the main model
engagement = 0.0120;                     % fraction of each force engaged (main model)
musket100  = 0.1*interp1([0 91 183 274 300],[0.75 0.6 0.4 0.13 0],100,'linear',0);  % casualties per shot at 100 m
r = engagement*(1/30)*musket100;         % French lost per UK soldier per second (2 shots/min)
b = engagement*(1/30)*(5/6)*musket100;   % UK lost per French soldier per second (1 in 6 misfire)
R0 = 16000;                              % UK infantry
B0 = 48000;                              % French infantry

%% 1. Exact solution
k = sqrt(r*b);                           % eigenvalues of [0 -b; -r 0] are +k and -k (real, so no oscillation)
Rex = @(t) R0*cosh(k*t) - sqrt(b/r)*B0*sinh(k*t);
Bex = @(t) B0*cosh(k*t) - sqrt(r/b)*R0*sinh(k*t);

%Invariant: r*R^2 - b*B^2 stays constant, so its sign decides the winner
C = r*R0^2 - b*B0^2;
if C < 0
    winner = "France";
    Tend = atanh(sqrt(r/b)*R0/B0)/k;     % time when R reaches 0
    survivors = sqrt(-C/b);              % French left (from the invariant with R = 0)
else
    winner = "UK";
    Tend = atanh(sqrt(b/r)*B0/R0)/k;     % time when B reaches 0
    survivors = sqrt(C/r);               % UK left (from the invariant with B = 0)
end

%% 2. ode45 with an event: stop when either side reaches zero
f = @(t,y) [-b*y(2); -r*y(1)];           % y = [R; B]
opts = odeset('RelTol',1e-8,'AbsTol',1e-6,'Events',@oneSideGone);
[tO,yO,tE] = ode45(f,[0 2*Tend],[R0;B0],opts);

%% 3. Fixed-step Euler (same method as the main model) at three step sizes
dts = [10 60 600];                       % s; the main model uses 10 s
eul = struct();
for j = 1:numel(dts)
    dt = dts(j);
    n = ceil(2*Tend/dt) + 1;
    t = (0:n-1)'*dt;
    y = zeros(n,2); y(1,:) = [R0 B0];
    for i = 1:n-1
        y(i+1,:) = max(0, y(i,:) + dt*[-b*y(i,2), -r*y(i,1)]);
        if any(y(i+1,:) == 0)            % one side gone: stop, like the ode45 event
            t = t(1:i+1); y = y(1:i+1,:);
            break
        end
    end
    eul(j).t = t; eul(j).y = y;
end

%% Results table
fprintf('\nSquare law check: r = %.3e /s, b = %.3e /s, time scale 1/k = %.1f h\n', r, b, 1/k/3600);
fprintf('Invariant r*R^2 - b*B^2 = %.3e  ->  %s wins\n\n', C, winner);
fprintf('%-16s %14s %16s %18s\n','Method','Battle ends (h)','Winner left','Max |R error|');
fprintf('%-16s %14.3f %16.0f %18s\n','Exact', Tend/3600, survivors, '-');
fprintf('%-16s %14.3f %16.0f %18.3f\n','ode45', tE(1)/3600, max(yO(end,:)), max(abs(yO(:,1)-Rex(tO))));
for j = 1:numel(dts)
    tt = eul(j).t; yy = eul(j).y;
    keep = tt < Tend;                    % compare only while the exact solution is valid
    fprintf('%-16s %14.3f %16.0f %18.3f\n', sprintf('Euler dt=%d s',dts(j)), tt(end)/3600, ...
        max(yy(end,:)), max(abs(yy(keep,1)-Rex(tt(keep)))));
end

%% Plot 1: solutions over time
th = linspace(0,Tend,400);
figure('Name','Square law solutions');
plot(th/3600, Rex(th), 'r-', th/3600, Bex(th), 'b-', 'LineWidth', 1.5); hold on
idx = round(linspace(1,numel(tO),25));
plot(tO(idx)/3600, yO(idx,1), 'ro', tO(idx)/3600, yO(idx,2), 'bo');
plot(eul(1).t/3600, eul(1).y(:,1), 'r--', eul(1).t/3600, eul(1).y(:,2), 'b--');
grid on
legend('UK exact','France exact','UK ode45','France ode45','UK Euler (10 s)','France Euler (10 s)','Location','east');
xlabel('Time (hours)'); ylabel('Soldiers remaining');
title('Square law: exact solution, ode45 and Euler agree')

%% Plot 2: error of each method
figure('Name','Numerical error');
semilogy(tO/3600, abs(yO(:,1)-Rex(tO)) + eps, 'k-', 'LineWidth', 1.5); hold on
styles = {'r--','m--','c--'};
for j = 1:numel(dts)
    tt = eul(j).t; keep = tt < Tend;
    semilogy(tt(keep)/3600, abs(eul(j).y(keep,1)-Rex(tt(keep))) + eps, styles{j}, 'LineWidth', 1.5);
end
grid on
legend('ode45', 'Euler dt = 10 s', 'Euler dt = 60 s', 'Euler dt = 600 s', 'Location', 'southeast');
xlabel('Time (hours)'); ylabel('|UK soldiers: numerical - exact|');
title('Euler error grows in proportion to the step size (first order)')

%% Plot 3: phase plane with the invariant
[Rg,Bg] = meshgrid(linspace(0,1.1*R0,300), linspace(0,1.1*B0,300));
figure('Name','Phase plane');
contour(Rg, Bg, r*Rg.^2 - b*Bg.^2, 15, 'LineColor', [0.7 0.7 0.7]); hold on
contour(Rg, Bg, r*Rg.^2 - b*Bg.^2, [0 0], 'k-', 'LineWidth', 1.5);   % C = 0: both sides wiped out together
plot(Rex(th), Bex(th), 'g-', 'LineWidth', 2);
plot(R0, B0, 'ko', 'MarkerFaceColor', 'k');
grid on
xlabel('UK soldiers R'); ylabel('French soldiers B');
legend('Invariant curves r R^2 - b B^2 = const', 'Even fight (const = 0)', 'This battle', 'Start', 'Location', 'northwest');
title('Phase plane: the battle slides along a hyperbola until one side reaches 0')

%% Event function for ode45
function [value, isterminal, direction] = oneSideGone(~, y)
%Stops ode45 when either side's strength falls to zero
    value = y;              % event when R = 0 or B = 0
    isterminal = [1; 1];    % stop the integration
    direction = [-1; -1];   % only when decreasing
end