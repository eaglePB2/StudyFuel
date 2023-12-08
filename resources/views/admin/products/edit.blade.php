<!-- Edit modal content for Products -->
<div id="edit-modal" class="modal fade" tabindex="-1" role="dialog" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-body">
                <div class="auth-brand text-center mt-2 mb-4 position-relative top-0">
                    <span><img src="{{ asset('images/logo.png') }}" height="128px"></span>
                </div>

                <form class="ps-3 pe-3" action="/edit" method="post" enctype="multipart/form-data">

                    <!-- Product ID (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="product_id" class="form-label">Product ID:</label>
                        <input type="text" id="product_id" name="product_id" class="form-control" disabled>
                    </div>

                    <!-- Partner ID -->
                    <div class="mb-3">
                        <label for="partner_id" class="form-label">Partner ID:</label>
                        <input class="form-control" type="text" id="partner_id" name="partner_id" required>
                    </div>

                    <!-- Partner Name -->
                    <div class="mb-3">
                        <label for="partner_name" class="form-label">Partner Name:</label>
                        <input class="form-control" type="text" id="partner_name" name="partner_name" required>
                    </div>

                    <!-- Tags -->
                    <div class="mb-3">
                        <label for="tags" class="form-label">Tags:</label>
                        <input class="form-control" type="text" id="tags" name="tags">
                    </div>

                    <!-- Description -->
                    <div class="mb-3">
                        <label for="description" class="form-label">Description:</label>
                        <textarea class="form-control" id="description" name="description" rows="3" required></textarea>
                    </div>

                    <!-- Price -->
                    <div class="mb-3">
                        <label for="price" class="form-label">Price:</label>
                        <input class="form-control" type="text" id="price" name="price" required>
                    </div>

                    <!-- Offer ID -->
                    <div class="mb-3">
                        <label for="offer_id" class="form-label">Offer ID:</label>
                        <input class="form-control" type="text" id="offer_id" name="offer_id" required>
                    </div>

                    <!-- Capsule Image (file upload) -->
                    <div class="mb-3">
                        <label for="capsule_image" class="form-label">Capsule Image:</label>
                        <input type="file" id="capsule_image" name="capsule_image" accept="image/*">
                    </div>

                    <!-- Duration -->
                    <div class="mb-3">
                        <label for="duration" class="form-label">Duration:</label>
                        <input class="form-control" type="text" id="duration" name="duration" required>
                    </div>

                    <!-- Status -->
                    <div class="mb-3">
                        <label for="status" class="form-label">Status:</label>
                        <input class="form-control" type="text" id="status" name="status" required>
                    </div>

                    {{-- <!-- Created (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="created" class="form-label">Created Date:</label>
                        <input type="text" id="created" name="created" class="form-control" disabled>
                    </div> --}}

                    <!-- Modified (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="modified" class="form-label">Last Modified:</label>
                        <input type="text" id="modified" name="modified" class="form-control" disabled>
                    </div>

                    <div class="mb-3 text-center">
                        <button class="btn btn-primary" type="submit">Update</button>
                    </div>

                </form>

            </div>
        </div><!-- /.modal-content -->
    </div><!-- /.modal-dialog -->
</div><!-- /.modal -->
