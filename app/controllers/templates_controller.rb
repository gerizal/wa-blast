class TemplatesController < ApplicationController
  before_action :set_template, only: [:show, :edit, :update, :destroy]

  def index
    @my_templates = current_user.templates.order(created_at: :desc)
    @public_templates = Template.public_templates.where.not(user: current_user).order(created_at: :desc)
  end

  def new
    @template = current_user.templates.build
  end

  def create
    @template = current_user.templates.build(template_params)
    if @template.save
      redirect_to templates_path, notice: "Template berhasil dibuat."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show; end

  def edit; end

  def update
    if @template.update(template_params)
      redirect_to templates_path, notice: "Template berhasil diperbarui."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @template.destroy
    redirect_to templates_path, notice: "Template dihapus."
  end

  private

  def set_template
    @template = current_user.templates.find(params[:id])
  end

  def template_params
    params.require(:template).permit(:name, :body, :media_type, :media_file, :is_public)
  end
end
