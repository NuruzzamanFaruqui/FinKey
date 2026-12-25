function R = run_E3b(P, T, scale)
%RUN_E3B  Larger predictors: longer history T and models SCALE times wider.
if nargin < 2, T = 32; end
if nargin < 3, scale = 4; end
%RUN_E3  Can a deep network learn to predict the next one-time code?
%   Task: from the previous 16 codes (low 4 bits of each), predict the next
%   code's low 4 bits (16 classes, chance = 6.25%).
%   B2 = LCG rolling code, FinKey = hardware-random codes.
rng(P.seed);
nSeq = 12000;  nTot = nSeq + T + 1;
% FinKey stream: low 4 bits of fresh cryptographic random values
fkVals = double(mod(fk_secure_rand(nTot), uint64(16)));
% B2 stream: low 4 bits of LCG outputs
[~, x] = fk_lcg_pool(ceil(nTot / 4) + 1, P, 13579);
lcgVals = double(mod(x(1:nTot), uint64(16)));

R.chance = 1 / 16;
streams = {lcgVals, fkVals};  names = {'B2', 'FinKey'};
models = {'LSTM', 'Transformer'};
for si = 1:2
    [X, Y] = make_seq(streams{si}, T, nSeq);
    nTr = round(0.8 * nSeq);
    for mi = 1:2
        try
            [acc, epochs] = train_one(models{mi}, X(1:nTr), Y(1:nTr), ...
                                      X(nTr+1:end), Y(nTr+1:end), scale);
        catch err
            warning('run_E3:%s', err.message);
            acc = NaN;  epochs = NaN;
        end
        R.(names{si}).(models{mi}).acc = acc;
        R.(names{si}).(models{mi}).epochs = epochs;
        fprintf('E3b T=%d x%d %-6s %-11s final val acc = %.3f\n', T, scale, names{si}, models{mi}, acc(end));
    end
end
end

function [X, Y] = make_seq(v, T, n)
X = cell(n, 1);  Y = zeros(n, 1);
for k = 1:n
    w = v(k:k + T - 1);
    B = zeros(4, T);
    for b = 1:4, B(b, :) = bitget(w, b); end
    X{k} = B;
    Y(k) = v(k + T);
end
Y = categorical(Y, 0:15);
end

function [acc, epochs] = train_one(model, Xtr, Ytr, Xva, Yva, scale)
T = size(Xtr{1}, 2);
switch model
    case 'LSTM'
        net = [sequenceInputLayer(4)
               lstmLayer(64 * scale, 'OutputMode', 'last')
               fullyConnectedLayer(16)
               softmaxLayer
               classificationLayer];
    case 'Transformer'
        lg = layerGraph([sequenceInputLayer(4, 'Name', 'in')
               fullyConnectedLayer(32 * scale, 'Name', 'emb')
               additionLayer(2, 'Name', 'add')
               selfAttentionLayer(4, 32 * scale, 'Name', 'att')
               layerNormalizationLayer('Name', 'ln')
               fullyConnectedLayer(64 * scale, 'Name', 'ff')
               reluLayer('Name', 'relu')
               globalAveragePooling1dLayer('Name', 'gap')
               fullyConnectedLayer(16, 'Name', 'out')
               softmaxLayer('Name', 'sm')
               classificationLayer('Name', 'cls')]);
        lg = addLayers(lg, positionEmbeddingLayer(32 * scale, T, 'Name', 'pos'));
        lg = connectLayers(lg, 'in', 'pos');
        lg = connectLayers(lg, 'pos', 'add/in2');
        net = lg;
end
maxEp = 30;  mb = 256;
itPerEp = floor(numel(Xtr) / mb);
opts = trainingOptions('adam', 'MaxEpochs', maxEp, 'MiniBatchSize', mb, ...
    'InitialLearnRate', 3e-3, 'Shuffle', 'every-epoch', ...
    'ValidationData', {Xva, Yva}, 'ValidationFrequency', itPerEp, ...
    'Verbose', false, 'Plots', 'none');
[~, info] = trainNetwork(Xtr, Ytr, net, opts);
va = info.ValidationAccuracy(:) / 100;
keep = ~isnan(va);
acc = va(keep)';
epochs = (0:numel(acc) - 1);
end
