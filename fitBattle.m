%Fit the least certain parameters so the model matches target casualties
%Needs runBattle.m in the same folder.

%Targets (men lost by the end of the run). CHANGE THESE if you find better sources.
ukTarget = 3400;   % [A] ~40% of the 8,458 British losses (Wellington's return) by ~16:30
frTarget = 6000;   % [A] d'Erlon's repulse (~3,000 prisoners + casualties) plus cavalry losses
targets = [ukTarget frTarget];

%Parameters being fitted: [engagement engagementArt visibility]
x0 = [0.0120 0.0775 0.57];   % current values in waterloo_lanchester.m (starting point)
lb = [0.001 0.005 0.05];     % lower limits
ub = [0.1   0.5   1.0];      % upper limits

%2 targets but 3 unknowns, so many answers fit. lambda adds a small penalty
%for moving away from x0, so the fit picks the smallest change that works.
lambda = 0.01;

%Search in log space so values stay positive; clamp to the limits
toX = @(z) min(max(exp(z),lb),ub);
err = @(z) sum(((runBattle(toX(z)) - targets)./targets).^2) ...
         + lambda*sum(log(toX(z)./x0).^2);

opts = optimset('Display','iter','TolX',1e-3,'TolFun',1e-5,'MaxFunEvals',200);
zBest = fminsearch(err, log(x0), opts);
xBest = toX(zBest);

lossStart = runBattle(x0);
[lossBest, sim] = runBattle(xBest, true);   % shows the plots for the best fit

fprintf('\n           engagement  engagementArt  visibility   UK lost   FR lost\n');
fprintf('start      %9.4f   %11.4f   %9.3f   %7.0f   %7.0f\n', x0, lossStart);
fprintf('best fit   %9.4f   %11.4f   %9.3f   %7.0f   %7.0f\n', xBest, lossBest);
fprintf('target                                         %7.0f   %7.0f\n', targets);
fprintf('\nCopy the best-fit values');