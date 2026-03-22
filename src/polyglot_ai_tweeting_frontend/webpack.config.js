const path = require('path');
const HtmlWebpackPlugin = require('html-webpack-plugin');
const CopyWebpackPlugin = require('copy-webpack-plugin');
const webpack = require('webpack');

const CANISTER_ID = process.env.CANISTER_ID_POLYGLOT_AI_TWEETING_CANISTER || 'bkyz2-fmaaa-aaaaa-qaaaq-cai';
const IC_HOST    = process.env.IC_HOST || (process.env.NODE_ENV === 'production'
    ? 'https://ic0.app'
    : 'http://localhost:4943');

module.exports = {
    entry: './src/index.js',
    output: {
        filename: 'bundle.js',
        path: path.resolve(__dirname, 'dist'),
        publicPath: '/',
    },
    module: {
        rules: [
            {
                test: /\.(js|jsx)$/,
                exclude: /node_modules/,
                use: {
                    loader: 'babel-loader',
                    options: { presets: ['@babel/preset-env', '@babel/preset-react'] },
                },
            },
            {
                test: /\.css$/,
                use: ['style-loader', 'css-loader'],
            },
            {
                test: /\.(png|svg|jpg|jpeg|gif|webp)$/i,
                type: 'asset/resource',
            },
        ],
    },
    resolve: {
        extensions: ['.js', '.jsx'],
        fallback: {
            buffer: false,
            crypto: false,
            stream: false,
        },
    },
    plugins: [
        new HtmlWebpackPlugin({
            template: './public/index.html',
            filename: './index.html',
        }),
        new CopyWebpackPlugin({
            patterns: [
                { from: 'public/.ic-assets.json5', to: '.ic-assets.json5' },
                { from: 'public/pat', to: 'pat' },
            ],
        }),
        new webpack.DefinePlugin({
            'process.env.CANISTER_ID': JSON.stringify(CANISTER_ID),
            'process.env.CANISTER_ID_POLYGLOT_AI_TWEETING_CANISTER': JSON.stringify(CANISTER_ID),
            'process.env.IC_HOST': JSON.stringify(IC_HOST),
            'process.env.NODE_ENV': JSON.stringify(process.env.NODE_ENV || 'production'),
        }),
    ],
    devServer: {
        historyApiFallback: true,
        port: 3001,
        proxy: [
            {
                context: ['/api'],
                target: 'http://localhost:4943',
                changeOrigin: true,
            },
        ],
    },
};
