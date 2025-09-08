class PostsController < ApplicationController
  before_action :set_post, only: [:show, :update, :destroy]

  def index
    posts = Post&.all
    render json: { posts: posts }
  end

  def show
    render json: { post: @post }
  end

  # For API, we usually skip `new`
  # def new
  #   post = Post.new(post_params)
  #   if post.save
  #     render json: { post: post }, status: :created
  #   else
  #     render json: { errors: post.errors.full_messages }, status: :unprocessable_entity
  #   end
  # end

  def create
    post = current_user.posts.new(post_params)
    if post.save
      render json: { post: post }, status: :created
    else
      render json: { errors: post.errors.full_messages }, status: :unprocessable_content
    end
  end

  def update
    if current_user == @post.user && @post.update(post_params)
      render json: { post: @post }
    else
      render json: { errors: @post.errors.full_messages }, status: :unprocessable_content
    end
  end

  def destroy
    if @post.destroy
      render json: {post: @post}
    else
      render json: { errors: "Post could not be deleted" }, status: :unprocessable_entity
    end
  end

  private

  def set_post
    @post = Post.find_by(id: params[:id])
    render json: { error: "Post not found" }, status: :not_found unless @post
  end

  def post_params
    params.require(:post).permit(:caption)
  end
end
