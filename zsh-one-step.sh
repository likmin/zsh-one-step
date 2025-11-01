#!/bin/bash

# ============================================================================
# 一键配置 Oh-My-Zsh 环境脚本
# 包含: Zsh, Oh-My-Zsh, 插件和主题配置
# ============================================================================

set -e  # 遇到错误立即退出

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 日志函数
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 检查是否为root用户
if [ "$EUID" -eq 0 ]; then 
    log_error "请不要使用root用户运行此脚本"
    exit 1
fi

# ============================================================================
# 1. 安装 Zsh
# ============================================================================
install_zsh() {
    log_info "检查 Zsh 是否已安装..."
    
    if command -v zsh &> /dev/null; then
        log_success "Zsh 已安装: $(zsh --version)"
    else
        log_info "开始安装 Zsh..."
        sudo apt update
        sudo apt install -y zsh
        log_success "Zsh 安装完成"
    fi
}

# ============================================================================
# 2. 安装 Oh-My-Zsh
# ============================================================================
install_oh_my_zsh() {
    log_info "检查 Oh-My-Zsh 是否已安装..."
    
    if [ -d "$HOME/.oh-my-zsh" ]; then
        log_warning "Oh-My-Zsh 已存在，跳过安装"
    else
        log_info "开始安装 Oh-My-Zsh..."
        
        # 安装必要的工具
        sudo apt install -y git curl wget
        
        # 使用官方安装脚本 (非交互式)
        sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
        
        log_success "Oh-My-Zsh 安装完成"
    fi
}

# ============================================================================
# 3. 安装插件
# ============================================================================
install_plugins() {
    local ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
    
    log_info "开始安装插件..."
    
    # zsh-autosuggestions
    if [ -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]; then
        log_warning "zsh-autosuggestions 已存在，跳过安装"
    else
        log_info "安装 zsh-autosuggestions..."
        git clone https://github.com/zsh-users/zsh-autosuggestions.git \
            "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
        log_success "zsh-autosuggestions 安装完成"
    fi
    
    # zsh-syntax-highlighting
    if [ -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]; then
        log_warning "zsh-syntax-highlighting 已存在，跳过安装"
    else
        log_info "安装 zsh-syntax-highlighting..."
        git clone https://github.com/zsh-users/zsh-syntax-highlighting.git \
            "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
        log_success "zsh-syntax-highlighting 安装完成"
    fi
    
    # zsh-fast-syntax-highlighting
    if [ -d "$ZSH_CUSTOM/plugins/fast-syntax-highlighting" ]; then
        log_warning "zsh-fast-syntax-highlighting 已存在，跳过安装"
    else
        log_info "安装 zsh-fast-syntax-highlighting..."
        git clone https://github.com/zdharma-continuum/fast-syntax-highlighting.git \
            "$ZSH_CUSTOM/plugins/fast-syntax-highlighting"
        log_success "zsh-fast-syntax-highlighting 安装完成"
    fi
    
    # zsh-autocomplete
    if [ -d "$ZSH_CUSTOM/plugins/zsh-autocomplete" ]; then
        log_warning "zsh-autocomplete 已存在，跳过安装"
    else
        log_info "安装 zsh-autocomplete..."
        git clone --depth 1 https://github.com/marlonrichert/zsh-autocomplete.git \
            "$ZSH_CUSTOM/plugins/zsh-autocomplete"
        log_success "zsh-autocomplete 安装完成"
    fi
}

# ============================================================================
# 4. 配置 .zshrc
# ============================================================================
configure_zshrc() {
    log_info "配置 .zshrc 文件..."
    
    local ZSHRC="$HOME/.zshrc"
    
    # 备份原有配置
    if [ -f "$ZSHRC" ]; then
        cp "$ZSHRC" "$ZSHRC.backup.$(date +%Y%m%d_%H%M%S)"
        log_info "已备份原有配置到 $ZSHRC.backup.*"
    fi
    
    # 设置主题为 steeef
    if grep -q "^ZSH_THEME=" "$ZSHRC"; then
        sed -i 's/^ZSH_THEME=.*/ZSH_THEME="steeef"/' "$ZSHRC"
    else
        echo 'ZSH_THEME="steeef"' >> "$ZSHRC"
    fi
    
    # 配置插件列表
    if grep -q "^plugins=" "$ZSHRC"; then
        # 替换现有插件配置
        sed -i '/^plugins=/c\plugins=(git zsh-autosuggestions zsh-syntax-highlighting fast-syntax-highlighting zsh-autocomplete)' "$ZSHRC"
    else
        # 添加插件配置
        echo 'plugins=(git zsh-autosuggestions zsh-syntax-highlighting fast-syntax-highlighting zsh-autocomplete)' >> "$ZSHRC"
    fi
    
    # 添加一些有用的配置（如果不存在）
    if ! grep -q "HIST_STAMPS" "$ZSHRC"; then
        cat >> "$ZSHRC" << 'EOF'

# History configuration
HIST_STAMPS="yyyy-mm-dd"
HISTSIZE=10000
SAVEHIST=10000

# Autocomplete configuration
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

# Autosuggestions configuration
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#666666"
ZSH_AUTOSUGGEST_STRATEGY=(history completion)

EOF
    fi
    
    log_success ".zshrc 配置完成"
}

# ============================================================================
# 5. 设置 Zsh 为默认 Shell
# ============================================================================
set_default_shell() {
    log_info "设置 Zsh 为默认 Shell..."
    
    local current_shell=$(echo $SHELL)
    local zsh_path=$(which zsh)
    
    if [ "$current_shell" = "$zsh_path" ]; then
        log_success "Zsh 已经是默认 Shell"
    else
        # 检查 zsh 是否在 /etc/shells 中
        if ! grep -q "$zsh_path" /etc/shells; then
            log_info "将 Zsh 添加到 /etc/shells..."
            echo "$zsh_path" | sudo tee -a /etc/shells
        fi
        
        log_info "更改默认 Shell 到 Zsh..."
        chsh -s "$zsh_path"
        log_success "默认 Shell 已设置为 Zsh"
        log_warning "需要注销并重新登录才能生效"
    fi
}

# ============================================================================
# 6. 验证安装
# ============================================================================
verify_installation() {
    log_info "验证安装..."
    
    local errors=0
    
    # 检查 Zsh
    if ! command -v zsh &> /dev/null; then
        log_error "Zsh 未正确安装"
        ((errors++))
    fi
    
    # 检查 Oh-My-Zsh
    if [ ! -d "$HOME/.oh-my-zsh" ]; then
        log_error "Oh-My-Zsh 未正确安装"
        ((errors++))
    fi
    
    # 检查插件
    local ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
    local plugins=("zsh-autosuggestions" "zsh-syntax-highlighting" "fast-syntax-highlighting" "zsh-autocomplete")
    
    for plugin in "${plugins[@]}"; do
        if [ ! -d "$ZSH_CUSTOM/plugins/$plugin" ] && [ ! -d "$ZSH_CUSTOM/plugins/zsh-$plugin" ]; then
            log_error "插件 $plugin 未正确安装"
            ((errors++))
        fi
    done
    
    # 检查 .zshrc
    if [ ! -f "$HOME/.zshrc" ]; then
        log_error ".zshrc 文件不存在"
        ((errors++))
    fi
    
    if [ $errors -eq 0 ]; then
        log_success "所有组件验证通过！"
        return 0
    else
        log_error "发现 $errors 个错误"
        return 1
    fi
}

# ============================================================================
# 主函数
# ============================================================================
main() {
    echo "============================================================================"
    echo "                    Oh-My-Zsh 一键配置脚本                                  "
    echo "============================================================================"
    echo ""
    
    log_info "开始配置环境..."
    echo ""
    
    # 执行安装步骤
    install_zsh
    echo ""
    
    install_oh_my_zsh
    echo ""
    
    install_plugins
    echo ""
    
    configure_zshrc
    echo ""
    
    set_default_shell
    echo ""
    
    verify_installation
    echo ""
    
    echo "============================================================================"
    log_success "配置完成！"
    echo ""
    log_info "下一步操作："
    echo "  1. 如果这是第一次安装，请注销并重新登录以应用更改"
    echo "  2. 或者运行: exec zsh"
    echo "  3. 然后运行: source ~/.zshrc"
    echo ""
    log_info "如需查看备份的配置文件，请查看: ~/.zshrc.backup.*"
    echo "============================================================================"
}

# 运行主函数
main