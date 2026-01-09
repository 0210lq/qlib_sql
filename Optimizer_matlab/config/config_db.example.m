% 数据库配置示例文件（MATLAB）
% 使用说明：
%   1. 复制此文件为 config_db.m
%   2. 填写实际的数据库连接信息
%   3. 确保 config_db.m 不要提交到 Git（已在 .gitignore 中配置）

function db_config = config_db()
    % 返回数据库配置结构体

    % MySQL 数据库连接信息
    db_config.host = 'your-mysql-host.example.com';
    db_config.port = 3306;
    db_config.database = 'your_database_name';
    db_config.username = 'your_username';
    db_config.password = 'your_password';

    % JDBC 驱动配置
    % 下载 MySQL Connector/J: https://dev.mysql.com/downloads/connector/j/
    db_config.jdbc_driver = 'com.mysql.cj.jdbc.Driver';
    db_config.jdbc_url = sprintf('jdbc:mysql://%s:%d/%s?useSSL=false&serverTimezone=UTC', ...
        db_config.host, db_config.port, db_config.database);

    % 连接选项
    db_config.connection_timeout = 30;  % 超时时间（秒）
    db_config.max_retries = 3;          % 最大重试次数

    % 表名配置
    db_config.tables.stock_data = 'data_stock';
    db_config.tables.index_component = 'data_indexcomponent';
    db_config.tables.prediction_scores = 'prediction_scores';
    db_config.tables.weights = 'portfolio_weights';

    % 数据处理配置
    db_config.fetch_size = 10000;       % 每次获取的记录数
    db_config.batch_size = 5000;        % 批量插入大小

    % 日志配置
    db_config.log_enabled = true;       % 是否启用日志
    db_config.log_dir = '../logs';      % 日志目录

    % 显示配置信息（可选，用于调试）
    % fprintf('数据库配置已加载:\n');
    % fprintf('  主机: %s:%d\n', db_config.host, db_config.port);
    % fprintf('  数据库: %s\n', db_config.database);
    % fprintf('  用户: %s\n', db_config.username);
end

% 测试数据库连接（可选）
function test_connection()
    % 测试数据库连接是否正常
    db_config = config_db();

    try
        % 尝试建立连接
        conn = database(db_config.database, ...
                       db_config.username, ...
                       db_config.password, ...
                       db_config.jdbc_driver, ...
                       db_config.jdbc_url);

        if isopen(conn)
            fprintf('数据库连接成功！\n');
            close(conn);
        else
            error('数据库连接失败！');
        end
    catch ME
        fprintf('连接测试失败: %s\n', ME.message);
        rethrow(ME);
    end
end
