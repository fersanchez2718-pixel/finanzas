const express = require('express');
const cors = require('cors');
const path = require('path');
require('dotenv').config({ path: path.resolve(__dirname, '../.env') });

const app = express();
const port = process.env.PORT || 3000;

require('./config/db');
const { seedMateriaPrima } = require('./utils/seed');
const { optionalAuth } = require('./middleware/auth.middleware');

const authRoutes = require('./routes/auth.routes');
const materiaPrimaRoutes = require('./routes/materiaPrima.routes');
const inventarioRoutes = require('./routes/inventario.routes');
const comprasRoutes = require('./routes/compras.routes');
const productosRoutes = require('./routes/productos.routes');
const ventasRoutes = require('./routes/ventas.routes');
const mermasRoutes = require('./routes/mermas.routes');
const gastosOperativosRoutes = require('./routes/gastosOperativos.routes');
const nominaRoutes = require('./routes/nomina.routes');
const proveedoresRoutes = require('./routes/proveedores.routes');
const usuariosRoutes = require('./routes/usuarios.routes');
const dashboardRoutes = require('./routes/dashboard.routes');

app.use(cors());
app.use(express.json());

app.get('/api/health', (req, res) => {
  res.json({ status: 'OK', message: 'API funcionando correctamente conectada a Finanzas_BD' });
});

app.use('/api/auth', authRoutes);

app.use('/api', optionalAuth);

app.use('/api/materia-prima', materiaPrimaRoutes);
app.use('/api/inventario', inventarioRoutes);
app.use('/api/compras', comprasRoutes);
app.use('/api/productos', productosRoutes);
app.use('/api/ventas', ventasRoutes);
app.use('/api/mermas', mermasRoutes);
app.use('/api/gastos-operativos', gastosOperativosRoutes);
app.use('/api/nomina', nominaRoutes);
app.use('/api/proveedores', proveedoresRoutes);
app.use('/api/usuarios', usuariosRoutes);
app.use('/api/dashboard', dashboardRoutes);

app.listen(port, '0.0.0.0', async () => {
  console.log(`Servidor Backend corriendo en http://localhost:${port} (accesible en red local: http://0.0.0.0:${port})`);
  await seedMateriaPrima();
});
