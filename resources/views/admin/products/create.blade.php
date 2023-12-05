<!-- Create Product modal content -->
<div id="create-modal" class="modal fade" tabindex="-1" role="dialog" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-body">
                <div class="auth-brand text-center mt-2 mb-4 position-relative top-0">
                    <span><img src="{{ asset('images/logo.png') }}" height="128px"></span>
                </div>

                <form class="ps-3 pe-3" action="/create" method="post" enctype="multipart/form-data">

                    <!-- Product ID (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="product_id" class="form-label">Product ID:</label>
                        <input type="text" id="product_id" name="product_id" class="form-control" disabled>
                    </div>

                    <!-- Partner ID (select box) -->
                    <div class="mb-3">
                        <label for="partner_id" class="form-label">Partner ID:</label>
                        <select class="form-control" id="partner_id" name="partner_id" required>
                            <!-- Add options dynamically based on your data -->
                            <option value="101">Partner 1</option>
                            <option value="102">Partner 2</option>
                            <!-- Add more options as needed -->
                        </select>
                    </div>

                    <!-- Partner Name -->
                    <div class="mb-3">
                        <label for="partner_name" class="form-label">Partner Name:</label>
                        <input class="form-control" type="text" id="partner_name" name="partner_name" required
                            placeholder="Michael Zenaty">
                    </div>

                    <!-- Tags -->
                    <div class="mb-3">
                        <label for="tags" class="form-label">Tags:</label>
                        <input class="form-control" type="text" id="tags" name="tags">
                    </div>

                    <!-- Description -->
                    <div class="mb-3">
                        <label for="description" class="form-label">Description:</label>
                        <textarea class="form-control" id="description" name="description" rows="3"></textarea>
                    </div>

                    <!-- Quantity -->
                    <div class="mb-3">
                        <label for="quantity" class="form-label">Quantity:</label>
                        <input class="form-control" type="number" id="quantity" name="quantity" required>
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
                        <input type="file" id="capsule_image" name="capsule_image" accept="image/*" required>
                    </div>

                    <!-- Duration -->
                    <div class="mb-3">
                        <label for="duration" class="form-label">Duration:</label>
                        <input class="form-control" type="text" id="duration" name="duration" required>
                    </div>

                    <!-- Status -->
                    <div class="mb-3">
                        <label for="status" class="form-label">Status:</label>
                        <select class="form-control" id="status" name="status" required>
                            <option value="Active">Active</option>
                            <option value="Inactive">Inactive</option>
                        </select>
                    </div>

                    <!-- Created (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="created" class="form-label">Created Date:</label>
                        <input type="text" id="created" name="created" class="form-control" disabled>
                    </div>

                    <!-- Modified (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="modified" class="form-label">Last Modified:</label>
                        <input type="text" id="modified" name="modified" class="form-control" disabled>
                    </div>

                    <div class="mb-3 text-center">
                        <button class="btn btn-primary" type="submit">Create</button>
                    </div>

                </form>

            </div>
        </div><!-- /.modal-content -->
    </div><!-- /.modal-dialog -->
</div><!-- /.modal -->
