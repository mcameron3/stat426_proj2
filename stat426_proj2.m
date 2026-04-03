% Read the data table
data = readtable('OnlineNewsPopularity.csv');

% We have the following classes:
% Class 1: 1 - 820 shares
% Class 2: 820 - 1100 shares
% Class 3: 1100 - 1400 shares
% Class 4: 1400 - 2100 shares
% Class 5: 2100 - 4000 shares
% Class 6: 4000 - 8.433 x 10^5 shares

% Manually sort data to have equal class counts

[~, sorted_data] = sort(data.shares);
N = height(data);
bin_size = floor(N / 6);
data.Class = zeros(N, 1);

for i = 1 : 6
    if i < 6
        data.Class(sorted_data((i-1) * bin_size + 1 : i * bin_size)) = i;
    else
        data.Class(sorted_data((i-1)*bin_size + 1 : end)) = i;
    end
end

classCounts = tabulate(data.Class);

function [X_train, y_train, X_test, y_test, X_val, y_val] = splitDataset(X, y, percent, val_percent)
% X = features table (without target)
% y = labels vector (Class or shares)
% percent = fraction of data to use for training (0-1)
% val_percent = fraction of data to use for validation set 

classes = unique(y);  
X_train = [];
y_train = [];
X_test  = [];
y_test  = [];
X_val = [];
y_val = [];

% Achieve equal class counts in test/train sets 
for i = 1:length(classes)
    curr_class = find(y == classes(i)); 

    % Shuffle within the current class
    curr_class = curr_class(randperm(length(curr_class))); 
    
    % Per class size of training set 
    train_size = floor(percent * length(curr_class));
    % Same for validation set (if exists)
    val_size   = floor(val_percent * length(curr_class));
    
    % Find indices of training and testing sets
    train_indices = curr_class(1 : train_size);
    test_indices  = curr_class(train_size + val_size + 1 : end);
    val_indices   = curr_class(train_size + 1 : train_size + val_size);

    % Add those to the train, test, and validation sets
    X_train = [X_train; X(train_indices,:)]; 
    y_train = [y_train; y(train_indices)];
    
    X_test  = [X_test; X(test_indices,:)]; 
    y_test  = [y_test; y(test_indices)];

    X_val   = [X_val;   X(val_indices,:)];
    y_val   = [y_val;   y(val_indices)];
end

tabulate(y_train)
tabulate(y_test)
tabulate(y_val)
end

% Remove the shares variable from data 
X = data(:, setdiff(data.Properties.VariableNames, {'shares','Class'}));

y = data.Class;  

% CHANGE TRAINING SET PERCENT HERE
percent = 0.8; 
% CHANGE VALIDATION SET PERCENT HERE
val_percent = 0.05;

[X_train, y_train, X_test, y_test, X_val, y_val] = splitDataset(X, y, percent, val_percent);





