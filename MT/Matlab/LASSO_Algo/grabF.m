function F = grabF(x,gKernel,noisy,lambda)

F = imfilter(imfilter(x, gKernel, 'conv', 'symmetric') - noisy, gKernel, 'corr', 'symmetric') ...
           + lambda * sign(x);

